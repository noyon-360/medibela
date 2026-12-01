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

  /// Who the app is for: 'myself', 'caregiver' or 'child'
  /// (onboarding "4 Who is it for"). Used by `OnboardingRepo`.
  static const userType = 'user_type';

  /// The voice assistant: 'female' (Aria) or 'male' (Rohan)
  /// (onboarding "7 Choose assistant"). Used by `OnboardingRepo`.
  static const assistantVoice = 'assistant_voice';

  /// The name of the person taking the medicines: the user, or the person
  /// they care for / their child (onboarding "4b Your name", editable in
  /// Account). Shown on Home and in reminders. Local
  /// only, separate from the API account's [firstName], so it works
  /// offline and survives logout. Used by `ProfileRepo`.
  static const displayName = 'display_name';

  /// The intro pages the user has seen: JSON `{"<page id>": <version>}`,
  /// e.g. `{"reminders":1,"scan":2}`. Only page ids and numbers. A new or
  /// changed page (`IntroPage.version`) shows again after an update.
  /// Used by `IntroRepo`.
  static const introSeen = 'intro_seen';

  /// Standard / Elder / High contrast: 'standard', 'elder' or
  /// 'high_contrast'. Used by `ThemeModeRepo`.
  static const colourMode = 'colour_mode';

  // ===========================================================================
  // Signed-in user
  // ===========================================================================

  /// API access token. Used by `AuthStorageService`.
  static const accessToken = 'access_token';

  /// API refresh token. Used by `AuthStorageService`.
  static const refreshToken = 'refresh_token';

  /// The signed-in user's server id. Used by `AuthStorageService`.
  static const userId = 'user_id';

  /// The signed-in user's role from the API. Used by `AuthStorageService`.
  static const role = 'role';

  /// The profile image URL. Used by `AuthStorageService`.
  static const profileImage = 'profile_image';

  /// The user's first name. Used by `AuthStorageService`.
  static const firstName = 'first_name';

  /// The user's last name. Used by `AuthStorageService`.
  static const lastName = 'last_name';

  /// The account username. Used by `AuthStorageService`.
  static const username = 'username';

  /// The account email. Used by `AuthStorageService`.
  static const email = 'email';

  /// The accounts saved on this device (JSON list) for account switching.
  /// Used by `AuthStorageService`.
  static const accountsList = 'accounts_list';

  // ===========================================================================
  // Groups
  // ===========================================================================

  /// Device settings: kept on logout, removed by "Delete all my data".
  static const settings = [
    appLanguage,
    onboardingDone,
    introSeen,
    userType,
    assistantVoice,
    displayName,
    colourMode,
  ];

  /// The signed-in user's data: removed on logout.
  static const userData = [
    accessToken,
    refreshToken,
    userId,
    role,
    profileImage,
    firstName,
    lastName,
    username,
    email,
    accountsList,
  ];

  /// Every key: removed by "Delete all my data".
  static const all = [...settings, ...userData];
}
