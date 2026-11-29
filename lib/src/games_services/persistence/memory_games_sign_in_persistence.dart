import 'games_sign_in_persistence.dart';

/// A [GamesSignInPersistence] that only keeps the value in memory, for
/// tests.
class MemoryOnlyGamesSignInPersistence implements GamesSignInPersistence {
  bool? _enabled;

  MemoryOnlyGamesSignInPersistence([this._enabled]);

  @override
  Future<bool?> getEnabled() async => _enabled;

  @override
  Future<void> setEnabled(bool value) async => _enabled = value;
}
