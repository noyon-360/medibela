import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Spacing scale from Foundations → "Spacing and radius".
/// Handoff notes: 20 pt side margins, 8 pt grid, 12–16 pt gaps inside cards.
class AppSpacing {
  AppSpacing._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12; // card inner gap (handoff notes)
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// 20 pt left/right screen margin.
  static const double screen = 20;
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: screen,
  );
}

/// Radius scale from Foundations (r8, r16, r24, full) plus the
/// `radius/md` variable (14) that cards, buttons and chips are bound to.
class AppRadius {
  AppRadius._();

  static const double sm = 8;
  static const double md = 14; // `radius/md`, the most used radius
  static const double lg = 16;
  static const double xl = 24;
  static const double full = 999;

  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(md));
}

/// Sizes from Handoff notes → "Device and grid".
class AppSizes {
  AppSizes._();

  /// Minimum tap target (44 × 44 pt).
  static const double minTap = 44;

  /// Primary button height: Standard 52 pt, Elder 64 pt.
  static const double buttonHeight = 52;
  static const double buttonHeightElder = 64;

  // Splash (Figma "Splash loading" 86:209 / 86:219 / 86:229, 402 × 874).

  /// White logo tile, 88 × 88, radius 28, pill icon 40.
  static const double splashLogo = 88;
  static const double splashLogoRadius = 28;
  static const double splashLogoIcon = 40;

  /// Tagline text box width.
  static const double splashTaglineWidth = 260;

  /// Loading bar 160 × 6; the status text sits 14 below it.
  static const double splashBarWidth = 160;
  static const double splashBarHeight = 6;
  static const double splashBarLabelGap = 14;

  /// Bar top at y 640 of the 874 frame, as a fraction of screen height.
  static const double splashBarTopFraction = 640 / 874;

  /// Minimum space between the tagline and the bar (large text sizes).
  static const double splashBarMinGap = AppSpacing.xl;
}

extension AppModeContext on BuildContext {
  /// Button height for the current mode (52, or 64 in Elder). Read from
  /// `filledButtonTheme`, which [AppTheme] sets per mode.
  double get buttonHeight =>
      Theme.of(this).filledButtonTheme.style?.minimumSize
          ?.resolve({})
          ?.height ??
      AppSizes.buttonHeight;

  /// True in Elder mode (Settings → Accessibility → Elder mode).
  bool get isElderMode => buttonHeight >= AppSizes.buttonHeightElder;

  /// System "Reduce motion": no rotation, no pulse (Loading spec).
  bool get reduceMotion => MediaQuery.maybeDisableAnimationsOf(this) ?? false;
}

class AppShadows {
  AppShadows._();

  /// `Elevation/Card`: #0E1B2C @ 6%, y 2, blur 8. Used on every card.
  static const List<BoxShadow> card = [
    BoxShadow(color: AppColors.shadowCard, offset: Offset(0, 2), blurRadius: 8),
  ];
}
