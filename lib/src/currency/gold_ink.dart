// Copyright 2022, the Flutter project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../game_internals/lesson.dart';
import 'persistence/gold_ink_persistence.dart';

/// Goldtinte reward per seal for a new best time (#120): 1 / 2 / 3 for
/// seal I / II / III. Deliberately small - Goldtinte is only earned by
/// beating one's own record, and a Joker costs 12 (see
/// `jokerPriceInGoldInk`), so two fully completed verses (1+2+3 each) pay
/// for exactly one.
const goldInkBaseReward = {
  Difficulty.slow: 1,
  Difficulty.normal: 2,
  Difficulty.insane: 3,
};

/// Goldtinte granted for watching a rewarded ad in the shop (#54 Phase D
/// addendum) - with the small per-run rewards of #120 it has to be a
/// worthwhile chunk (#120: at least 7), a bit over half a Joker.
const goldInkRewardedAdAmount = 7;

/// Goldtinte earned for a run on [difficulty] (#120).
///
/// Only a new best time earns anything ([isNewBest], see
/// `VerseProgress.isNewBestTime`) - repeating a verse without beating your
/// record pays nothing, which keeps Goldtinte from being farmed. On top of
/// the seal's base reward: +50% if [blindBonus] applies (the verse text
/// was hidden the whole run, same bonus and stacking as `Score.fromResult`);
/// halved, rounded down, if [jokerUsed] applies (any joker was used this
/// run, #53) - it never touches stars, score or leaderboards.
int goldInkForRun(Difficulty difficulty,
    {required bool isNewBest,
    bool blindBonus = false,
    bool jokerUsed = false}) {
  if (!isNewBest) return 0;
  var amount = goldInkBaseReward[difficulty]!.toDouble();
  if (blindBonus) amount *= 1.5;
  if (jokerUsed) return (amount / 2).floor();
  return amount.round();
}

/// Tracks the player's Goldtinte ("gold ink") balance - the in-game
/// currency earned by finishing verses (#54). Spending it on Jokers is a
/// later step (#53).
class GoldInkController extends ChangeNotifier {
  final GoldInkPersistence _store;

  int _balance = 0;

  GoldInkController(GoldInkPersistence store) : _store = store;

  int get balance => _balance;

  Future<void> getLatestFromStore() async {
    _balance = await _store.getBalance();
    notifyListeners();
  }

  /// Adds [amount] to the balance and persists it.
  void earn(int amount) {
    if (amount <= 0) return;
    _balance += amount;
    notifyListeners();
    unawaited(_store.saveBalance(_balance));
  }

  /// Deducts [amount] from the balance if there's enough (#54 Phase D
  /// shop); returns whether the spend went through.
  bool spend(int amount) {
    if (amount <= 0 || _balance < amount) return false;
    _balance -= amount;
    notifyListeners();
    unawaited(_store.saveBalance(_balance));
    return true;
  }
}
