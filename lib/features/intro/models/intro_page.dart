import '../../../l10n/app_localizations.dart';

/// The intro carousel pages, in order. Figma "1 · Onboarding" →
/// 3.1 Intro (29:211), 3.2 Intro (29:246), 3.3 Intro (29:281).
///
/// Each page = animated picture (`IntroArt`) + title + body. Text comes
/// from l10n, so the page list itself holds no user-facing strings.
enum IntroPage {
  /// 3.1: clock, "Never miss a dose".
  reminders,

  /// 3.2: scan, "Scan the pack, see the medicine".
  scan,

  /// 3.3: users, "Care that includes family".
  family;

  /// One loop of the picture animation (Figma 112:168 story, smoothed):
  /// intro → hold with idle motion → exit back to the first frame. The
  /// loop repeats while the page is on screen; it never changes the page.
  Duration get artLoop => switch (this) {
    reminders => const Duration(milliseconds: 4200),
    scan || family => const Duration(milliseconds: 4400),
  };

  String title(AppLocalizations l10n) => switch (this) {
    reminders => l10n.introRemindersTitle,
    scan => l10n.introScanTitle,
    family => l10n.introFamilyTitle,
  };

  String body(AppLocalizations l10n) => switch (this) {
    reminders => l10n.introRemindersBody,
    scan => l10n.introScanBody,
    family => l10n.introFamilyBody,
  };

  bool get isLast => index == values.length - 1;
}
