import '../../../core/constants/assets_const.dart';
import '../../../l10n/app_localizations.dart';

/// Who will use MediBela. Figma "4 Who is it for" (29:318), one card each.
///
/// Saved as [code] (never the label) so a language change can't break it.
/// Later screens use it to tune reminders and text size.
///
/// "For my child" only changes the view (parent-controlled); the app never
/// calculates doses (Handoff notes → Safety and legal: child doses come
/// from a clinician).
enum UserType {
  /// "For myself": card 1, selected by default.
  myself('myself'),

  /// "For someone I care for": a parent, partner or relative.
  caregiver('caregiver'),

  /// "For my child": simple dosing, parent-controlled view.
  child('child');

  const UserType(this.code);

  /// Value stored in secure storage.
  final String code;

  static const fallback = UserType.myself;

  /// Parses a stored value. Unknown, tampered or missing → null.
  static UserType? fromCode(String? code) {
    for (final t in values) {
      if (t.code == code) return t;
    }
    return null;
  }

  /// Figma icons: user / users / heart.
  String get icon => switch (this) {
    myself => AppAssets.icons.user,
    caregiver => AppAssets.icons.users,
    child => AppAssets.icons.heart,
  };

  String title(AppLocalizations l10n) => switch (this) {
    myself => l10n.whoMyselfTitle,
    caregiver => l10n.whoCaregiverTitle,
    child => l10n.whoChildTitle,
  };

  String body(AppLocalizations l10n) => switch (this) {
    myself => l10n.whoMyselfBody,
    caregiver => l10n.whoCaregiverBody,
    child => l10n.whoChildBody,
  };
}
