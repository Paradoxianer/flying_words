// Copyright 2022, the Flutter project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import '../../l10n/gen/app_localizations.dart';

/// Where the game can be played in the browser; shared along with a win
/// (#6, #30).
const flyingWordsUrl = 'https://paradoxianer.github.io/flying_words/';

/// The game's Play Store page, so a shared win doubles as an invitation.
const playStoreUrl =
    'https://play.google.com/store/apps/details?id=de.heilsarmee.flying_words';

/// Builds the text shared when the player wins (#6): reference, stars,
/// score, the learned verse itself and where to get the game. Pure so it
/// can be tested; the actual share sheet is triggered separately.
String winShareText(
  AppLocalizations l10n, {
  required String verse,
  required String verseText,
  required int stars,
  required int maxStars,
  required int score,
  bool blindRun = false,
}) {
  return l10n.shareWinText(
    verse,
    '★' * stars + '☆' * (maxStars - stars),
    score,
    blindRun ? ' 🙈 blind!' : '',
    verseText.trim(),
    playStoreUrl,
    flyingWordsUrl,
  );
}
