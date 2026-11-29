import 'package:flutter_test/flutter_test.dart';
import 'package:flying_words/src/game_internals/lesson.dart';

void main() {
  test('Stage 2 flies slightly slower than its score reference (#128)', () {
    expect(difficultyFlightTime[Difficulty.normal]!,
        greaterThan(difficultySpeed[Difficulty.normal]!));
    // ... but only "very minimally".
    expect(difficultyFlightTime[Difficulty.normal]!.inMilliseconds,
        lessThanOrEqualTo(2500));
  });

  test('Stage 1 and 3 keep their flight time', () {
    expect(difficultyFlightTime[Difficulty.slow],
        difficultySpeed[Difficulty.slow]);
    expect(difficultyFlightTime[Difficulty.insane],
        difficultySpeed[Difficulty.insane]);
  });
}
