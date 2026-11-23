import '../../../l10n/app_localizations.dart';

/// The intro carousel pages, in order. Figma "1 · Onboarding" →
/// 3.1 Intro (29:211), 3.2 Intro (29:246), 3.3 Intro (29:281), plus 3.4
/// "Easy to read" (not in Figma yet; same layout as 3.1–3.3).
///
/// Each page = animated picture (`IntroArt`) + title + body. Text comes
/// from l10n, so the page list itself holds no user-facing strings.
///
/// Seen tracking (`IntroRepo`): the app saves, per page, the [version] the
/// user has seen under its [id]. After an app update, a user who finished
/// onboarding sees again only the pages that are new or whose version
/// changed (`IntroMode.update`).
///
/// When you change the intro:
/// - **Changed a page** (text, picture, meaning): bump its [version].
///   A typo fix that changes nothing for the user doesn't need a bump.
/// - **New page**: add a value with a new [id] and `version: 1`.
/// - **Removed page**: delete the value; its saved entry is dropped on the
///   next save. Never reuse its [id] for a different page.
/// - Never change an existing [id] (renaming the Dart value is fine): a new
///   id counts as a new page, so everyone would see it again.
enum IntroPage {
  /// 3.1: clock, "Never miss a dose".
  reminders(id: 'reminders', version: 1),

  /// 3.2: scan, "Scan the pack, see the medicine".
  scan(id: 'scan', version: 1),

  /// 3.3: users, "Care that includes family".
  family(id: 'family', version: 1),

  /// 3.4: "Easy to read, your way". Shows that the app has Standard,
  /// Elder and High contrast looks; it doesn't change the app's theme
  /// (choosing a mode belongs to the future theme settings).
  display(id: 'display', version: 1);

  const IntroPage({required this.id, required this.version});

  /// Stable storage id: snake_case, never changed, never reused.
  final String id;

  /// Content version, starting at 1. Bump it when the page changes.
  final int version;

  /// The page with [id], or null for an unknown / removed page.
  static IntroPage? fromId(String id) {
    for (final p in values) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// The pages the user hasn't seen in their current version, in carousel
  /// order. [seen] maps page id → version seen (from `IntroRepo`).
  static List<IntroPage> pending(Map<String, int> seen) => [
    for (final p in values)
      if (seen[p.id] != p.version) p,
  ];

  /// One loop of the picture animation (Figma 112:168 story, smoothed):
  /// intro → hold with idle motion → exit back to the first frame. The
  /// loop repeats while the page is on screen; it never changes the page.
  Duration get artLoop => switch (this) {
    reminders => const Duration(milliseconds: 4200),
    scan || family => const Duration(milliseconds: 4400),
    display => const Duration(milliseconds: 6000),
  };

  String title(AppLocalizations l10n) => switch (this) {
    reminders => l10n.introRemindersTitle,
    scan => l10n.introScanTitle,
    family => l10n.introFamilyTitle,
    display => l10n.introDisplayTitle,
  };

  String body(AppLocalizations l10n) => switch (this) {
    reminders => l10n.introRemindersBody,
    scan => l10n.introScanBody,
    family => l10n.introFamilyBody,
    display => l10n.introDisplayBody,
  };
}

/// Why the intro is open.
enum IntroMode {
  /// First run, inside onboarding: every page, then "4 Who is it for".
  onboarding,

  /// Onboarding was finished before, but this app version has new or
  /// changed pages: only those, then Home.
  update,
}
