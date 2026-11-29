import 'package:shared_preferences/shared_preferences.dart';

import 'games_sign_in_persistence.dart';

/// A [GamesSignInPersistence] backed by `package:shared_preferences`.
class LocalStorageGamesSignInPersistence extends GamesSignInPersistence {
  static const _key = 'gamesSignInEnabled';

  final Future<SharedPreferences> instanceFuture =
      SharedPreferences.getInstance();

  @override
  Future<bool?> getEnabled() async {
    final prefs = await instanceFuture;
    return prefs.getBool(_key);
  }

  @override
  Future<void> setEnabled(bool value) async {
    final prefs = await instanceFuture;
    await prefs.setBool(_key, value);
  }
}
