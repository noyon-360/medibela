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

  // Intro 1–3 (Figma 29:211 / 29:246 / 29:281, 402 × 874).

  /// `brand/primary-soft` picture card: 430 tall on the 874 frame, radius 28.
  static const double introHeroHeight = 430;
  static const double introHeroRadius = 28;

  /// Card height as a share of the screen, so small phones keep room for
  /// the text (430 / 874).
  static const double introHeroHeightFraction = 430 / 874;

  /// Smallest card height (small phones, large text).
  static const double introHeroMinHeight = 200;

  /// Card → title gap (28) and title → body gap (10).
  static const double introTextTop = 28;
  static const double introTitleGap = 10;

  /// Page dots: active 24 × 8, inactive 8 × 8, radius 4, gap 6.
  static const double pageDotActiveWidth = 24;
  static const double pageDotSize = 8;
  static const double pageDotGap = 6;

  // Onboarding 4–8 (Figma 29:318, 29:367, 29:438, 29:484, 29:546).

  /// Who is it for: card at least 100 tall (padding 16), 52 icon square
  /// (radius 16) with a 24 icon, 14 gap to the text.
  static const double choiceCardMinHeight = 100;
  static const double choiceIconBox = 52;
  static const double choiceIcon = 24;
  static const double choiceGap = 14;

  /// Safety note: 96 badge (radius 32) with a 44 shield; 22 icons in the
  /// privacy card. The body text is inset 6 more than the margins (350 wide).
  static const double safetyBadge = 96;
  static const double safetyBadgeRadius = 32;
  static const double safetyBadgeIcon = 44;
  static const double safetyPointIcon = 22;
  static const double safetyBodyInset = 6;

  /// Choose assistant: 84 orb, 10 gaps inside the card (padding 20),
  /// Preview pill (padding 12 / 6, 16 icon, 6 gap), 18 info icon.
  static const double assistantOrb = 84;
  static const double assistantCardGap = 10;
  static const double assistantCardPadding = 20;
  static const double previewPillPadH = 12;
  static const double previewPillPadV = 6;
  static const double previewPillHeight = 32;
  static const double previewIcon = 16;
  static const double previewIconGap = 6;
  static const double noteIcon = 18;
  static const double noteIconGap = 10;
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

  /// `Elevation/Raised`: #0E1B2C @ 10%, y 8, blur 24. Cards floating over
  /// a picture (intro animation cards).
  static const List<BoxShadow> raised = [
    BoxShadow(
      color: AppColors.shadowRaised,
      offset: Offset(0, 8),
      blurRadius: 24,
    ),
  ];
}

/// Geometry of the intro animations, Figma "Onboarding intro · Animation"
/// (112:168). Every value is on the 270 × 320 Figma canvas; the canvas is
/// scaled to fit the intro picture card (362 × 430 on the 402 frame).
class AppIntroArt {
  AppIntroArt._();

  static const double canvasWidth = 270;
  static const double canvasHeight = 320;

  /// Text inside the picture grows at most this much with the system text
  /// size (the picture has a fixed size; the page text grows freely).
  static const double maxTextScale = 1.3;

  // Floating card ("8:00 AM · Take Paracetamol"): 14 / 10 padding,
  // radius 16, 32 icon circle with an 18 icon, 10 gap. It sits at y 236
  // and slides up from y 330.
  static const double chipTop = 236;
  static const double chipHiddenTop = 330;
  static const double chipMaxWidth = 256;
  static const double chipPadH = 14;
  static const double chipPadV = 10;
  static const double chipRadius = 16;
  static const double chipGap = 10;
  static const double chipIconCircle = 32;
  static const double chipIcon = 18;

  // Intro 1: 110 alarm circle (52 clock) centred at (135, 130), rings
  // with a 3 pt stroke spread from 110 to 230.
  static const Offset alarmCentre = Offset(135, 130);
  static const double alarm = 110;
  static const double alarmIcon = 52;
  static const double ringStroke = 3;

  /// Ripple rings grow from the alarm size to 230.
  static const double ringEnd = 230;

  /// The floating card drops this far as it leaves.
  static const double chipExitDrop = 40;

  // Intro 2: 200 × 150 scan frame at (35, 45), radius 18, 3 pt stroke,
  // dashes 8 on / 6 off. 130 × 90 pack at (70, 75), radius 12, 34 pill at
  // 14, grey lines 70 / 50 × 8 at y 58 / 72. 190 × 4 scan line at x 40.
  static const Rect scanFrame = Rect.fromLTWH(35, 45, 200, 150);
  static const double scanFrameRadius = 18;
  static const double scanStroke = 3;
  static const double scanDash = 8;
  static const double scanGap = 6;
  static const Rect pack = Rect.fromLTWH(70, 75, 130, 90);
  static const double packRadius = 12;
  static const double packInset = 14;
  static const double packIcon = 34;
  static const double packLineTop = 58;
  static const double packLineGap = 14;
  static const double packLineLong = 70;
  static const double packLineShort = 50;
  static const double packLineHeight = 8;
  static const double scanLineStart = 40;
  static const double scanLineWidth = 190;
  static const double scanLineHeight = 4;

  /// Soft trail behind the moving scan line, and the dash travel speed
  /// (points per second) while scanning.
  static const double scanGlow = 28;
  static const double scanDashSpeed = 24;

  // Intro 3: 76 circles (34 icon) at x 24 ("You") and 170 (caregiver),
  // y 90; 13 pt labels 8 below. The 4 pt link starts at x 100, y 126 and
  // grows to 70. 30 heart circle (16 icon) at (120, 113).
  static const double personTop = 90;
  static const double youStart = 24;
  static const double caregiverStart = 170;
  static const double person = 76;
  static const double personIcon = 34;
  static const double personLabelGap = 8;
  static const double personLabelWidth = 120;
  static const double linkStart = 100;
  static const double linkTop = 126;
  static const double linkHeight = 4;
  static const Offset heart = Offset(120, 113);
  static const double heartCircle = 30;
  static const double heartIcon = 16;

  // Intro 4 (Easy to read; not in Figma yet): mode chip at y 20 with an
  // 18 glyph. The sample screen is built at real phone size (362, the
  // 402 frame minus the 20 pt margins) so its text and button use the
  // real Standard / Elder sizes, then scaled into 230 at (20, 84):
  // 16 inset, radius 24; card 16 padding, 48 pill disc (24 icon), 56 (28)
  // in Elder, 12 gap; border 1, 2 in High contrast.
  // Reduce motion: three 150-wide previews stacked 12 apart, each named
  // 12 beside it.
  static const double displayChipTop = 20;
  static const double displayGlyph = 18;
  static const double displayScreenTop = 84;
  static const double displayScreenSide = 20;
  static const double displaySampleWidth = 362;
  static const double displaySamplePad = 16;
  static const double displaySampleRadius = 24;
  static const double displayDisc = 48;
  static const double displayDiscElder = 56;
  static const double displayDiscIcon = 24;
  static const double displayDiscIconElder = 28;
  static const double displayGap = 12;
  static const double displayBorder = 1;
  static const double displayBorderContrast = 2;
  static const double displayStillWidth = 150;
  static const double displayStillGap = 12;
}
