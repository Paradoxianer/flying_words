import 'package:in_app_review/in_app_review.dart';
import 'package:logging/logging.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The platform's rating dialog. Abstract so tests can fake it.
abstract class ReviewBackend {
  Future<bool> isAvailable();
  Future<void> requestReview();
}

/// [ReviewBackend] using Google Play's / the App Store's in-app review
/// sheet (`package:in_app_review`).
class InAppReviewBackend implements ReviewBackend {
  @override
  Future<bool> isAvailable() => InAppReview.instance.isAvailable();

  @override
  Future<void> requestReview() => InAppReview.instance.requestReview();
}

/// Remembers how many wins the player has and whether they were asked.
abstract class ReviewPromptPersistence {
  Future<int> getWins();
  Future<void> setWins(int value);
  Future<bool> getAsked();
  Future<void> setAsked(bool value);
}

class LocalStorageReviewPromptPersistence implements ReviewPromptPersistence {
  static const _winsKey = 'reviewPromptWins';
  static const _askedKey = 'reviewPromptAsked';

  final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();

  @override
  Future<int> getWins() async => (await _prefs).getInt(_winsKey) ?? 0;

  @override
  Future<void> setWins(int value) async =>
      (await _prefs).setInt(_winsKey, value);

  @override
  Future<bool> getAsked() async => (await _prefs).getBool(_askedKey) ?? false;

  @override
  Future<void> setAsked(bool value) async =>
      (await _prefs).setBool(_askedKey, value);
}

/// For tests.
class MemoryOnlyReviewPromptPersistence implements ReviewPromptPersistence {
  int wins = 0;
  bool asked = false;

  @override
  Future<int> getWins() async => wins;

  @override
  Future<void> setWins(int value) async => wins = value;

  @override
  Future<bool> getAsked() async => asked;

  @override
  Future<void> setAsked(bool value) async => asked = value;
}

/// Asks for a store rating once, after the player's [winsBeforeAsking]th
/// win - a moment they enjoy the game, not on first launch. Never asks
/// again afterwards, whatever they answered (the store doesn't tell us,
/// and it limits how often the sheet may appear anyway).
class ReviewPrompter {
  static final _log = Logger('ReviewPrompter');

  static const winsBeforeAsking = 3;

  final ReviewBackend backend;
  final ReviewPromptPersistence persistence;

  ReviewPrompter({required this.backend, required this.persistence});

  /// Call once per won level. Returns whether the rating sheet was
  /// requested. Never throws - a failing review must not break the game.
  Future<bool> recordWin() async {
    try {
      if (await persistence.getAsked()) return false;
      final wins = await persistence.getWins() + 1;
      await persistence.setWins(wins);
      if (wins < winsBeforeAsking) return false;
      if (!await backend.isAvailable()) return false;
      await persistence.setAsked(true);
      await backend.requestReview();
      return true;
    } catch (e) {
      _log.warning('Review prompt failed: $e');
      return false;
    }
  }
}
