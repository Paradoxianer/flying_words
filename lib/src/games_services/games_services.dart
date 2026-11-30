// Copyright 2022, the Flutter project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:games_services/games_services.dart' as gs;
import 'package:logging/logging.dart';

import 'games_auth_backend.dart';
import 'leaderboard_ids.dart';
import 'persistence/games_sign_in_persistence.dart';
import 'persistence/memory_games_sign_in_persistence.dart';

/// Allows awarding achievements and leaderboard scores,
/// and also showing the platforms' UI overlays for achievements
/// and leaderboards.
///
/// A facade of `package:games_services`.
class GamesServicesController extends ChangeNotifier {
  static final Logger _log = Logger('GamesServicesController');

  final GamesAuthBackend _backend;
  final GamesSignInPersistence _persistence;

  GamesServicesController({
    GamesAuthBackend? backend,
    GamesSignInPersistence? persistence,
  })  : _backend = backend ?? PluginGamesAuthBackend(),
        _persistence = persistence ?? MemoryOnlyGamesSignInPersistence();

  final Completer<void> _initialized = Completer();
  bool _initializeStarted = false;

  bool _signedIn = false;

  /// Whether the player is signed in *and* wants to be (#126) - the
  /// synchronous view for UI; use [signedIn] to also wait for [initialize].
  bool get isSignedIn => _signedIn;

  /// Completes with the sign-in state once [initialize] has settled it.
  Future<bool> get signedIn async {
    await _initialized.future;
    return _signedIn;
  }

  /// Unlocks an achievement on Game Center / Play Games.
  ///
  /// You must provide the achievement ids via the [iOS] and [android]
  /// parameters.
  ///
  /// Does nothing when the game isn't signed into the underlying
  /// games service.
  Future<void> awardAchievement(
      {required String iOS, required String android}) async {
    if (!await signedIn) {
      _log.warning('Trying to award achievement when not logged in.');
      return;
    }

    try {
      await gs.GamesServices.unlock(
        achievement: gs.Achievement(
          androidID: android,
          iOSID: iOS,
        ),
      );
    } catch (e) {
      _log.severe('Cannot award achievement: $e');
    }
  }

  /// Settles the sign-in state at app start (#126).
  ///
  /// Checks silently first, so a returning player never sees a dialog. The
  /// sign-in prompt itself is only shown the very first time; whatever the
  /// player answers is remembered, so declining isn't asked again at every
  /// start. Signing in later, or out again, is up to the player via
  /// [signIn] / [signOut].
  ///
  /// Only the first call does anything; later calls wait for that one. The
  /// main menu calls this once the privacy notice is acknowledged, so the
  /// sign-in prompt never appears before the notice that explains it.
  Future<void> initialize() async {
    if (_initializeStarted) return _initialized.future;
    _initializeStarted = true;
    try {
      final enabled = await _persistence.getEnabled();
      if (enabled == false) {
        // The player signed out (or declined) - don't sign in behind their
        // back even if the platform account is still connected.
        _signedIn = false;
      } else {
        var signedIn = await _backend.isSignedIn();
        if (!signedIn && enabled == null) {
          signedIn = await _trySignIn();
        }
        _signedIn = signedIn;
        if (enabled == null) await _persistence.setEnabled(signedIn);
      }
    } catch (e) {
      _log.severe('Cannot log into GamesServices: $e');
      _signedIn = false;
    } finally {
      if (!_initialized.isCompleted) _initialized.complete();
      notifyListeners();
    }
  }

  /// Signs in on the player's explicit request, e.g. from the settings.
  /// Returns whether it worked.
  Future<bool> signIn() async {
    final signedIn = await _trySignIn();
    _signedIn = signedIn;
    if (signedIn) await _persistence.setEnabled(true);
    notifyListeners();
    return signedIn;
  }

  /// Signs the player out of the game: no more sign-in attempts and no more
  /// scores or achievements sent (#126). The platform offers no sign-out
  /// call, so the connection to the Play Games account itself can only be
  /// removed in the Play Games app.
  Future<void> signOut() async {
    _signedIn = false;
    await _persistence.setEnabled(false);
    notifyListeners();
  }

  Future<bool> _trySignIn() async {
    try {
      await _backend.signIn();
      // The API is unclear so we're checking to be sure. The sign-in call
      // returns a String, not a boolean, and there's no documentation
      // as to whether every non-error result means we're safely signed in.
      return await _backend.isSignedIn();
    } catch (e) {
      _log.severe('Cannot log into GamesServices: $e');
      return false;
    }
  }

  /// Launches the platform's UI overlay with achievements.
  Future<void> showAchievements() async {
    if (!await signedIn) {
      _log.severe('Trying to show achievements when not logged in.');
      return;
    }

    try {
      await gs.GamesServices.showAchievements();
    } catch (e) {
      _log.severe('Cannot show achievements: $e');
    }
  }

  /// Launches the platform's UI overlay listing every leaderboard (#14) -
  /// an empty leaderboard ID shows the full list rather than a single
  /// board.
  Future<void> showLeaderboards() async {
    if (!await signedIn) {
      _log.severe('Trying to show leaderboards when not logged in.');
      return;
    }

    try {
      await gs.GamesServices.showLeaderboards();
    } catch (e) {
      _log.severe('Cannot show leaderboards: $e');
    }
  }

  /// Submits [value] to the [category] leaderboard (#14).
  Future<void> submitLeaderboardScore(
      LeaderboardCategory category, int value) async {
    if (!await signedIn) {
      _log.warning('Trying to submit leaderboard when not logged in.');
      return;
    }

    _log.info('Submitting $value to the $category leaderboard.');

    try {
      await gs.GamesServices.submitScore(
        score: gs.Score(
          iOSLeaderboardID: LeaderboardIds.ios(category),
          androidLeaderboardID: LeaderboardIds.android(category),
          value: value,
        ),
      );
    } catch (e) {
      _log.severe('Cannot submit $category leaderboard score: $e');
    }
  }

  /// Submits the current standing in all three leaderboards (#14): total
  /// score, best single run, and how many verses are memorized. Meant to
  /// be called once after each finished run.
  Future<void> submitAllLeaderboardScores({
    required int totalScore,
    required int bestSingleRunScore,
    required int memorizedVerseCount,
  }) async {
    await submitLeaderboardScore(LeaderboardCategory.totalScore, totalScore);
    await submitLeaderboardScore(
        LeaderboardCategory.bestSingleRun, bestSingleRunScore);
    await submitLeaderboardScore(
        LeaderboardCategory.versesMemorized, memorizedVerseCount);
  }
}
