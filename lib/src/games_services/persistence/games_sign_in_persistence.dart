/// Remembers whether the player wants to be signed into Google Play Games
/// (#126), so the sign-in prompt is shown at most once instead of at every
/// app start.
abstract class GamesSignInPersistence {
  /// `true` if the player signed in, `false` if they declined or signed out
  /// again, `null` if they were never asked.
  Future<bool?> getEnabled();

  Future<void> setEnabled(bool value);
}
