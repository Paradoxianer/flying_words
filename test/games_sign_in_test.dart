import 'package:flutter_test/flutter_test.dart';
import 'package:flying_words/src/games_services/games_auth_backend.dart';
import 'package:flying_words/src/games_services/games_services.dart';
import 'package:flying_words/src/games_services/persistence/memory_games_sign_in_persistence.dart';

class _FakeBackend implements GamesAuthBackend {
  bool signedIn;

  /// What a call of [signIn] leads to: the player accepts or declines.
  final bool acceptsSignIn;
  final bool throwsOnSignIn;
  int signInCalls = 0;

  _FakeBackend(
      {this.signedIn = false,
      this.acceptsSignIn = true,
      this.throwsOnSignIn = false});

  @override
  Future<bool> isSignedIn() async => signedIn;

  @override
  Future<void> signIn() async {
    signInCalls++;
    if (throwsOnSignIn) throw Exception('sign-in failed');
    signedIn = acceptsSignIn;
  }
}

void main() {
  group('GamesServicesController sign-in persistence (#126)', () {
    test('first start: asks once and remembers acceptance', () async {
      final backend = _FakeBackend();
      final store = MemoryOnlyGamesSignInPersistence();
      final controller =
          GamesServicesController(backend: backend, persistence: store);

      await controller.initialize();

      expect(backend.signInCalls, 1);
      expect(controller.isSignedIn, isTrue);
      expect(await store.getEnabled(), isTrue);
    });

    test('initialize runs only once, even when the main menu calls it again',
        () async {
      final backend = _FakeBackend(acceptsSignIn: false);
      final controller = GamesServicesController(
          backend: backend, persistence: MemoryOnlyGamesSignInPersistence());

      await Future.wait([controller.initialize(), controller.initialize()]);
      await controller.initialize();

      expect(backend.signInCalls, 1);
    });

    test('first start: a declined prompt is remembered and never repeated',
        () async {
      final backend = _FakeBackend(acceptsSignIn: false);
      final store = MemoryOnlyGamesSignInPersistence();

      await GamesServicesController(backend: backend, persistence: store)
          .initialize();
      expect(backend.signInCalls, 1);
      expect(await store.getEnabled(), isFalse);

      // Next app start: no prompt again.
      final second =
          GamesServicesController(backend: backend, persistence: store);
      await second.initialize();
      expect(backend.signInCalls, 1);
      expect(second.isSignedIn, isFalse);
    });

    test('returning player who is already signed in sees no prompt', () async {
      final backend = _FakeBackend(signedIn: true);
      final store = MemoryOnlyGamesSignInPersistence(true);
      final controller =
          GamesServicesController(backend: backend, persistence: store);

      await controller.initialize();

      expect(backend.signInCalls, 0);
      expect(controller.isSignedIn, isTrue);
    });

    test('a player who signed in earlier but is now signed out is not '
        'prompted again', () async {
      final backend = _FakeBackend(signedIn: false);
      final controller = GamesServicesController(
          backend: backend, persistence: MemoryOnlyGamesSignInPersistence(true));

      await controller.initialize();

      expect(backend.signInCalls, 0);
      expect(controller.isSignedIn, isFalse);
    });

    test('a thrown sign-in error counts as declined, not as a crash', () async {
      final store = MemoryOnlyGamesSignInPersistence();
      final controller = GamesServicesController(
          backend: _FakeBackend(throwsOnSignIn: true), persistence: store);

      await controller.initialize();

      expect(controller.isSignedIn, isFalse);
      expect(await store.getEnabled(), isFalse);
    });

    test('signing out sticks, even though the platform account is still '
        'connected', () async {
      final backend = _FakeBackend(signedIn: true);
      final store = MemoryOnlyGamesSignInPersistence(true);
      final controller =
          GamesServicesController(backend: backend, persistence: store);
      await controller.initialize();

      await controller.signOut();
      expect(controller.isSignedIn, isFalse);

      final restarted =
          GamesServicesController(backend: backend, persistence: store);
      await restarted.initialize();
      expect(restarted.isSignedIn, isFalse);
      expect(backend.signInCalls, 0);
    });

    test('signing in again from the settings works after a decline', () async {
      final backend = _FakeBackend(acceptsSignIn: false);
      final store = MemoryOnlyGamesSignInPersistence();
      final controller =
          GamesServicesController(backend: backend, persistence: store);
      await controller.initialize();
      expect(controller.isSignedIn, isFalse);

      final accepting = _FakeBackend(acceptsSignIn: true);
      final later = GamesServicesController(backend: accepting, persistence: store);
      await later.initialize();
      expect(await later.signIn(), isTrue);
      expect(later.isSignedIn, isTrue);
      expect(await store.getEnabled(), isTrue);
    });

    test('listeners are notified about sign-in changes', () async {
      final controller = GamesServicesController(
          backend: _FakeBackend(signedIn: true),
          persistence: MemoryOnlyGamesSignInPersistence(true));
      await controller.initialize();

      var notified = 0;
      controller.addListener(() => notified++);
      await controller.signOut();

      expect(notified, 1);
    });
  });
}
