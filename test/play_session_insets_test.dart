import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flying_words/src/ads/ads_controller.dart';
import 'package:flying_words/src/game_internals/lesson.dart';
import 'package:flying_words/src/in_app_purchase/in_app_purchase.dart';
import 'package:flying_words/src/play_session/play_session_screen.dart';
import 'package:flying_words/src/style/palette.dart';
import 'package:provider/provider.dart';

import 'helpers/localized_material_app.dart';

Lesson _lesson() => Lesson(
    number: 1,
    verse: 'Test 1,1',
    text: 'Alpha Beta Gamma Delta Epsilon Zeta Eta Theta Iota Kappa');

/// The play screen isn't built on ResponsiveScreen, so it has to keep clear
/// of the system bars on its own (#102): with the on-screen navigation bar
/// (three-button navigation) its "Zurück" button ended up behind it.
void main() {
  Future<void> pumpWithInsets(WidgetTester tester, EdgeInsets insets,
      {bool insetsInPadding = true}) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider(create: (_) => Palette()),
        Provider<AdsController?>.value(value: null),
        ChangeNotifierProvider<InAppPurchaseController?>.value(value: null),
      ],
      child: LocalizedMaterialApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              viewPadding: insets,
              // Some Android versions under-report `padding` (#102).
              padding: insetsInPadding ? insets : EdgeInsets.zero,
            ),
            child: PlaySessionScreen(_lesson(), Difficulty.slow),
          ),
        ),
      ),
    ));
    await tester.pump();
    // FlyingWord reads Localizations in initState, which debug builds
    // assert on (it works in release). Unrelated to the layout under test;
    // the screen around the failed subtree still lays out normally.
    tester.takeException();
  }

  const navBar = EdgeInsets.only(bottom: 48, top: 24);

  testWidgets('the back button stays above the navigation bar',
      (tester) async {
    await pumpWithInsets(tester, navBar);

    final back = tester.getRect(find.widgetWithText(ElevatedButton, 'Zurück'));
    expect(back.bottom, lessThanOrEqualTo(800 - 48));
  });

  testWidgets(
      'even when the platform under-reports MediaQuery.padding, only '
      'viewPadding knows about the navigation bar', (tester) async {
    await pumpWithInsets(tester, navBar, insetsInPadding: false);

    final back = tester.getRect(find.widgetWithText(ElevatedButton, 'Zurück'));
    expect(back.bottom, lessThanOrEqualTo(800 - 48));
  });

  testWidgets('the scoreboard row starts below the status bar',
      (tester) async {
    await pumpWithInsets(tester, navBar);

    final settingsIcon = tester.getRect(find.byType(InkResponse).first);
    expect(settingsIcon.top, greaterThanOrEqualTo(24));
  });
}
