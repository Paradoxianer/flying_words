import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flying_words/l10n/gen/app_localizations.dart';
import 'package:flying_words/src/win_game/win_share.dart';

void main() {
  final de = lookupAppLocalizations(const Locale('de'));
  final en = lookupAppLocalizations(const Locale('en'));

  group('winShareText', () {
    test('includes verse, verse text, stars, score and both links', () {
      final text = winShareText(
        de,
        verse: 'Johannes 3, 16',
        verseText: 'Denn so sehr hat Gott die Welt geliebt ',
        stars: 2,
        maxStars: 3,
        score: 420,
      );
      expect(text, contains('Johannes 3, 16'));
      expect(text, contains('„Denn so sehr hat Gott die Welt geliebt“'));
      expect(text, contains('★★☆'));
      expect(text, contains('420 Punkte'));
      expect(text, contains(playStoreUrl));
      expect(text, contains(flyingWordsUrl));
      expect(text, isNot(contains('blind')));
    });

    test('marks a blind run', () {
      final text = winShareText(de,
          verse: 'v', verseText: 't', stars: 1, maxStars: 1, score: 10,
          blindRun: true);
      expect(text, contains('★'));
      expect(text, contains('blind'));
    });

    test('is English for English players', () {
      final text = winShareText(en,
          verse: 'John 3:16', verseText: 'For God so loved the world',
          stars: 3, maxStars: 3, score: 99);
      expect(text, contains('I learned John 3:16 by heart'));
      expect(text, contains('99 points'));
      expect(text, contains(playStoreUrl));
    });
  });
}
