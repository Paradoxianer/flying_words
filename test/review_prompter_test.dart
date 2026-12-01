import 'package:flutter_test/flutter_test.dart';
import 'package:flying_words/src/review/review_prompter.dart';

class _FakeBackend implements ReviewBackend {
  final bool available;
  final bool throws;
  int requests = 0;

  _FakeBackend({this.available = true, this.throws = false});

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<void> requestReview() async {
    requests++;
    if (throws) throw Exception('no store');
  }
}

void main() {
  group('ReviewPrompter', () {
    test('asks exactly once, on the third win', () async {
      final backend = _FakeBackend();
      final prompter = ReviewPrompter(
          backend: backend, persistence: MemoryOnlyReviewPromptPersistence());

      expect(await prompter.recordWin(), isFalse);
      expect(await prompter.recordWin(), isFalse);
      expect(await prompter.recordWin(), isTrue);
      expect(await prompter.recordWin(), isFalse);
      expect(backend.requests, 1);
    });

    test('remembers wins and the prompt across app starts', () async {
      final store = MemoryOnlyReviewPromptPersistence();
      final backend = _FakeBackend();
      for (var i = 0; i < 2; i++) {
        await ReviewPrompter(backend: backend, persistence: store).recordWin();
      }
      await ReviewPrompter(backend: backend, persistence: store).recordWin();
      await ReviewPrompter(backend: backend, persistence: store).recordWin();
      expect(backend.requests, 1);
    });

    test('does not use up the prompt while the store is unavailable',
        () async {
      final store = MemoryOnlyReviewPromptPersistence();
      for (var i = 0; i < 3; i++) {
        await ReviewPrompter(
                backend: _FakeBackend(available: false), persistence: store)
            .recordWin();
      }
      expect(store.asked, isFalse);

      final backend = _FakeBackend();
      expect(
          await ReviewPrompter(backend: backend, persistence: store)
              .recordWin(),
          isTrue);
    });

    test('a failing store call does not throw', () async {
      final prompter = ReviewPrompter(
          backend: _FakeBackend(throws: true),
          persistence: MemoryOnlyReviewPromptPersistence()..wins = 2);
      expect(await prompter.recordWin(), isFalse);
    });
  });
}
