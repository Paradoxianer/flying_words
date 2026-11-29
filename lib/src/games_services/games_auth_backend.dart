import 'package:games_services/games_services.dart' as gs;

/// The two platform calls [GamesServicesController] needs for signing in,
/// behind an interface so the sign-in decisions can be tested without the
/// plugin.
abstract class GamesAuthBackend {
  /// Whether the player is already signed in. Silent - never shows UI.
  Future<bool> isSignedIn();

  /// Signs in, which may show the platform's sign-in dialog.
  Future<void> signIn();
}

/// The real thing, backed by `package:games_services`.
class PluginGamesAuthBackend implements GamesAuthBackend {
  @override
  Future<bool> isSignedIn() => gs.GamesServices.isSignedIn;

  @override
  Future<void> signIn() => gs.GamesServices.signIn();
}
