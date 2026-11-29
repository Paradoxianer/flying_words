import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flying_words/src/challenges/challenges_controller.dart';
import 'package:flying_words/src/challenges/challenges_tab.dart';
import 'package:flying_words/src/challenges/persistence/memory_challenges_persistence.dart';
import 'package:flying_words/src/level_selection/levels.dart';
import 'package:flying_words/src/player_progress/persistence/memory_player_progress_persistence.dart';
import 'package:flying_words/src/player_progress/player_progress.dart';
import 'package:flying_words/src/style/palette.dart';
import 'package:provider/provider.dart';

import 'helpers/localized_material_app.dart';

Widget _wrap(ChallengesController challenges, {Locale? locale}) {
  return MultiProvider(
    providers: [
      Provider(create: (_) => Palette()),
      ChangeNotifierProvider(
          create: (_) =>
              PlayerProgress(MemoryOnlyPlayerProgressPersistence())),
      ChangeNotifierProvider.value(value: challenges),
    ],
    child: LocalizedMaterialApp(
      locale: locale ?? const Locale('de'),
      home: const Scaffold(body: ChallengesTab()),
    ),
  );
}

/// The in-memory persistence fakes disk latency with 500 ms timers, and
/// [ChallengesTab] chains a load and then a save - pump past both.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 600));
  }
}

void main() {
  setUpAll(() async {
    await loadCuratedVerses();
  });

  testWidgets('every challenge shows what it pays out (#129)', (tester) async {
    final challenges = ChallengesController(MemoryOnlyChallengesPersistence());
    await tester.pumpWidget(_wrap(challenges));
    await _settle(tester);

    expect(find.text('Belohnung: 1 Zufalls-Joker'), findsOneWidget);
    expect(find.byKey(const Key('reward-daily')), findsOneWidget);
    expect(find.text('Belohnung: 2 Zufalls-Joker'), findsOneWidget);
    expect(find.byKey(const Key('reward-weekly')), findsOneWidget);
    expect(find.text('Belohnung nach 3 Tagen: 1 Zufalls-Joker'),
        findsOneWidget);
    expect(find.text('Belohnung nach 7 Tagen: 1 Zufalls-Joker'),
        findsOneWidget);
  });

  testWidgets('the reward label is localized', (tester) async {
    final challenges = ChallengesController(MemoryOnlyChallengesPersistence());
    await tester.pumpWidget(_wrap(challenges, locale: const Locale('en')));
    await _settle(tester);

    expect(find.text('Reward: 2 random Jokers'), findsOneWidget);
    expect(find.text('Reward after 7 days: 1 random Joker'), findsOneWidget);
  });
}
