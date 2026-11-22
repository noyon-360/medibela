/// Every key the app writes to secure storage (`secureStorageProvider`).
///
/// Rules:
/// - Every secure-storage key is declared here and nowhere else; repos use
///   `KeyConst.x`, never a string literal. One place, so a typo can't
///   silently create a second key.
/// - Add each new key to ONE group: [settings] or [userData]. [all] is
///   built from the groups.
/// - snake_case names that describe the setting. Key names never contain
///   user data (a name, a medicine, an email…).
///
/// Clearing:
///   logout                → delete every key in [userData]
///   "Delete all my data"  → delete every key in [all]
class KeyConst {
  KeyConst._();

  // ===========================================================================
  // Device settings
  // ===========================================================================

  /// The chosen app language code ('en', 'bn', …). Used by `LanguageRepo`.
  static const appLanguage = 'app_language';

  /// 'true' once the user has finished every onboarding step. Until then
  /// the splash opens the Language screen, even if a language is saved.
  /// Used by `OnboardingRepo`.
  static const onboardingDone = 'onboarding_done';

  /// Standard / Elder / High contrast.
  /// Reserved: not saved yet (`themeModeProvider` TODO(storage)).
  static const colourMode = 'colour_mode';

  // ===========================================================================
  // Signed-in user
  // ===========================================================================

  /// API access token. Reserved: no login yet (8 Account).
  static const authToken = 'auth_token';

  /// API refresh token. Reserved: no login yet (8 Account).
  static const refreshToken = 'refresh_token';

  // ===========================================================================
  // Groups
  // ===========================================================================

  /// Device settings: kept on logout, removed by "Delete all my data".
  static const settings = [appLanguage, onboardingDone, colourMode];

  /// The signed-in user's data: removed on logout.
  static const userData = [authToken, refreshToken];

  /// Every key: removed by "Delete all my data".
  static const all = [...settings, ...userData];
}
