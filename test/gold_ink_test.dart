import 'package:flutter_test/flutter_test.dart';
import 'package:flying_words/src/currency/gold_ink.dart';
import 'package:flying_words/src/currency/persistence/memory_gold_ink_persistence.dart';
import 'package:flying_words/src/game_internals/lesson.dart';
import 'package:flying_words/src/jokers/joker_type_info.dart';

void main() {
  group('goldInkForRun (#120)', () {
    test('only a new best time earns Goldtinte', () {
      expect(goldInkForRun(Difficulty.slow, isNewBest: false), 0);
      expect(goldInkForRun(Difficulty.normal, isNewBest: false), 0);
      expect(goldInkForRun(Difficulty.insane, isNewBest: false), 0);
      // Not even the blind bonus turns a non-record into a reward.
      expect(
          goldInkForRun(Difficulty.slow, isNewBest: false, blindBonus: true),
          0);
    });

    test('a new best time pays 1 / 2 / 3 for seal I / II / III', () {
      expect(goldInkForRun(Difficulty.slow, isNewBest: true), 1);
      expect(goldInkForRun(Difficulty.normal, isNewBest: true), 2);
      expect(goldInkForRun(Difficulty.insane, isNewBest: true), 3);
    });

    test('two fully completed verses pay for exactly one Joker', () {
      final perVerse = goldInkBaseReward.values.reduce((a, b) => a + b);
      expect(2 * perVerse, jokerPriceInGoldInk);
    });

    test('the blind bonus adds 50%, rounded', () {
      expect(
          goldInkForRun(Difficulty.slow, isNewBest: true, blindBonus: true), 2);
      expect(
          goldInkForRun(Difficulty.normal, isNewBest: true, blindBonus: true),
          3);
      expect(
          goldInkForRun(Difficulty.insane, isNewBest: true, blindBonus: true),
          5);
    });

    test('using a joker halves the total, rounded down (#53)', () {
      expect(goldInkForRun(Difficulty.slow, isNewBest: false, jokerUsed: true),
          0);
      expect(goldInkForRun(Difficulty.slow, isNewBest: true, jokerUsed: true),
          0);
      expect(
          goldInkForRun(Difficulty.normal, isNewBest: true, jokerUsed: true),
          1);
      expect(
          goldInkForRun(Difficulty.insane, isNewBest: true, jokerUsed: true),
          1);
      // Blind + joker: 3 * 1.5 * 0.5 = 2.25 -> 2.
      expect(
        goldInkForRun(Difficulty.insane,
            isNewBest: true, blindBonus: true, jokerUsed: true),
        2,
      );
    });

    test('a rewarded ad is worth at least 7 Goldtinte', () {
      expect(goldInkRewardedAdAmount, greaterThanOrEqualTo(7));
    });
  });

  group('GoldInkController', () {
    test('starts at zero and earn() adds to the balance', () {
      final controller = GoldInkController(MemoryOnlyGoldInkPersistence());
      expect(controller.balance, 0);

      controller.earn(10);
      expect(controller.balance, 10);

      controller.earn(15);
      expect(controller.balance, 25);
    });

    test('earn() persists the new balance', () async {
      final store = MemoryOnlyGoldInkPersistence();
      final controller = GoldInkController(store);
      controller.earn(20);

      // Flush the simulated async persistence write.
      await Future<void>.delayed(const Duration(milliseconds: 600));
      expect(await store.getBalance(), 20);
    });

    test('getLatestFromStore loads a previously persisted balance',
        () async {
      final store = MemoryOnlyGoldInkPersistence();
      await store.saveBalance(42);

      final controller = GoldInkController(store);
      await controller.getLatestFromStore();
      expect(controller.balance, 42);
    });

    test('earn() ignores non-positive amounts', () {
      final controller = GoldInkController(MemoryOnlyGoldInkPersistence());
      controller.earn(0);
      controller.earn(-5);
      expect(controller.balance, 0);
    });

    test('spend() deducts the balance and persists it when affordable',
        () async {
      final store = MemoryOnlyGoldInkPersistence();
      final controller = GoldInkController(store);
      controller.earn(20);

      expect(controller.spend(12), isTrue);
      expect(controller.balance, 8);

      await Future<void>.delayed(const Duration(milliseconds: 600));
      expect(await store.getBalance(), 8);
    });

    test('spend() fails and leaves the balance untouched when short', () {
      final controller = GoldInkController(MemoryOnlyGoldInkPersistence());
      controller.earn(10);

      expect(controller.spend(12), isFalse);
      expect(controller.balance, 10);
    });

    test('spend() ignores non-positive amounts', () {
      final controller = GoldInkController(MemoryOnlyGoldInkPersistence());
      controller.earn(10);

      expect(controller.spend(0), isFalse);
      expect(controller.spend(-5), isFalse);
      expect(controller.balance, 10);
    });
  });
}
