import 'package:flutter/material.dart';

class AppFonts {
  AppFonts._();

  // Must match the `family:` name in pubspec.yaml.
  // Handoff notes: "Plus Jakarta Sans only."
  static const String main = 'PlusJakartaSans';
}

/// Text styles: the Figma "Text/*" styles, one-to-one.
///
/// Colour is NOT baked in. The text inherits `colors.textPrimary` from the
/// theme, so it follows Standard / Elder / High contrast automatically.
/// For secondary or brand-coloured text, add the colour from the palette:
///
///   Text('8:00 AM · 1 tablet',
///       style: AppTextStyles.caption.copyWith(color: context.colors.textSecondary))
///
/// Elder mode uses the `elder*` styles (22–30 pt). Handoff notes:
/// "Elder/* text styles plus the Elder colour mode. One main action per
/// screen." AppTheme.elder maps them into the TextTheme for you.
class AppTextStyles {
  AppTextStyles._();

  // ===========================================================================
  // STANDARD
  // ===========================================================================

  /// Text/Headline · 32 / 40 · ExtraBold.
  /// Large hero text (onboarding, store, accessibility screens).
  static const TextStyle headline = TextStyle(
    fontFamily: AppFonts.main,
    fontSize: 32,
    fontWeight: .w800,
    height: 40 / 32,
  );

  /// Text/Display · 28 / 36 · Bold.
  static const TextStyle display = TextStyle(
    fontFamily: AppFonts.main,
    fontSize: 28,
    fontWeight: .w700,
    height: 36 / 28,
  );

  /// Text/Title · 22 / 30 · Bold. Screen titles ("Today", "Medicines").
  static const TextStyle title = TextStyle(
    fontFamily: AppFonts.main,
    fontSize: 22,
    fontWeight: .w700,
    height: 30 / 22,
  );

  /// Text/Heading · 18 / 26 · SemiBold. Card titles, medicine names
  /// ("Metformin 500 mg"), "Doing well today".
  static const TextStyle heading = TextStyle(
    fontFamily: AppFonts.main,
    fontSize: 18,
    fontWeight: .w600,
    height: 26 / 18,
  );

  /// Text/Price · 18 / 24 · Bold. Prices in the Store.
  static const TextStyle price = TextStyle(
    fontFamily: AppFonts.main,
    fontSize: 18,
    fontWeight: .w700,
    height: 24 / 18,
  );

  /// Text/Body · 16 / 24 · Regular. Default paragraph text.
  static const TextStyle body = TextStyle(
    fontFamily: AppFonts.main,
    fontSize: 16,
    fontWeight: .w400,
    height: 24 / 16,
  );

  /// Text/Body strong · 16 / 24 · SemiBold. Emphasised body / list titles.
  static const TextStyle bodyStrong = TextStyle(
    fontFamily: AppFonts.main,
    fontSize: 16,
    fontWeight: .w600,
    height: 24 / 16,
  );

  /// Text/Button · 16 / 24 · SemiBold. Button labels.
  static const TextStyle button = TextStyle(
    fontFamily: AppFonts.main,
    fontSize: 16,
    fontWeight: .w600,
    height: 24 / 16,
  );

  /// Text/Label · 14 / 20 · Medium. Status labels ("Taken", "Upcoming"),
  /// chips, form labels, bottom-nav labels.
  static const TextStyle label = TextStyle(
    fontFamily: AppFonts.main,
    fontSize: 14,
    fontWeight: .w500,
    height: 20 / 14,
  );

  /// Text/Caption · 13 / 18 · Regular. Meta text ("8:00 AM · 1 tablet",
  /// "3 doses left. Next at 1:00 PM.").
  static const TextStyle caption = TextStyle(
    fontFamily: AppFonts.main,
    fontSize: 13,
    fontWeight: .w400,
    height: 18 / 13,
  );

  /// Text/Overline · 12 / 16 · SemiBold · 6% tracking.
  /// Section headers on Today ("MORNING", "AFTERNOON", "NIGHT").
  /// Apply .toUpperCase() to the text.
  static const TextStyle overline = TextStyle(
    fontFamily: AppFonts.main,
    fontSize: 12,
    fontWeight: .w600,
    height: 16 / 12,
    letterSpacing: 12 * 0.06, // Figma letterSpacing 6 (%)
  );

  // ===========================================================================
  // ELDER (section 8 · Elder screens)
  // ===========================================================================

  /// Text/Elder/Title · 30 / 42 · Bold.
  static const TextStyle elderTitle = TextStyle(
    fontFamily: AppFonts.main,
    fontSize: 30,
    fontWeight: .w700,
    height: 42 / 30,
  );

  /// Text/Elder/Body · 22 / 34 · Regular.
  static const TextStyle elderBody = TextStyle(
    fontFamily: AppFonts.main,
    fontSize: 22,
    fontWeight: .w400,
    height: 34 / 22,
  );

  /// Text/Elder/Strong · 22 / 32 · SemiBold.
  static const TextStyle elderStrong = TextStyle(
    fontFamily: AppFonts.main,
    fontSize: 22,
    fontWeight: .w600,
    height: 32 / 22,
  );

  /// Text/Elder/Button · 24 / 32 · Bold.
  static const TextStyle elderButton = TextStyle(
    fontFamily: AppFonts.main,
    fontSize: 24,
    fontWeight: .w700,
    height: 32 / 24,
  );

  /// Text/Elder/Label · 18 / 26 · Medium.
  static const TextStyle elderLabel = TextStyle(
    fontFamily: AppFonts.main,
    fontSize: 18,
    fontWeight: .w500,
    height: 26 / 18,
  );
}
