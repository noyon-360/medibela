import 'package:flutter/material.dart';

/// Colors for MediBela (mobile app).
///
/// Values come from the Figma variables on the "Foundations" page.
/// Screen names match the frame names on the "MediBela · All screens" page.
/// "Used on" notes list the Figma sections whose layers are bound to that
/// variable.
///
/// Sections:
///   1 Onboarding   → Splash, Language, Intro 1–3, Who is it for,
///                    Permissions, Safety note, Choose assistant, Account
///   2 Today & Meds → Home, Today, Alarm, Medicines, Medicine detail,
///                    Add medicine, Add · Scan result / Schedule / Review,
///                    Missed dose sheet, Dose taken
///   3 Records      → Records, Record detail, Add record, Insights,
///                    Doctor report
///   4 Family       → Caregiver · People / Amma / Invite, Child profile,
///                    Emergency card, Edit emergency card
///   5 Settings     → Account, Language, Reminder settings, Voice assistant,
///                    Privacy and backup, Accessibility
///   6–7 Store      → Store home, Product detail, Cart, Prescription upload,
///                    Order tracking, Search results, Choose pharmacy,
///                    Checkout, Order placed, Orders, Assistant sheet
///   8 Accessibility→ Elder · Today / Alarm / Add medicine / Emergency,
///                    High contrast · Today
///   9 States       → Empty today, Loading, Error, Offline, Large text,
///                    RTL · Home (Arabic)
///
/// The design has 3 colour MODES: Standard, Elder and High contrast.
/// [AppColors] holds the Standard values as `const` (use it when the colour
/// must not change with the mode). For anything that should follow the
/// user's Accessibility setting, read [AppPalette] from the theme instead:
///
///   final c = context.colors;   // AppPalette for the current mode
///   Container(color: c.bgCard)
///
/// Designer rules (Handoff notes → "Type and colour"):
///   • Variables only. Do not hard-code hex values in widgets.
///   • Orange ([accentOffer]) is for offers only.
///   • Status colours are for meaning only, ALWAYS with an icon and a word
///     (e.g. ✓ "Taken", ⏱ "Upcoming").
///   • Body text contrast 4.5:1 in Standard, 7:1 in Elder & High contrast.
class AppColors {
  AppColors._();

  // ===========================================================================
  // BRAND
  // ===========================================================================

  /// #0A7B6C. `brand/primary`. Brand teal, the main color of the app.
  /// Used on every section (1–9).
  /// Fill:  Primary buttons, the selected day in the Today week strip,
  ///        the progress ring ("1/4 Doing well today"), active bottom-nav
  ///        icon + label (Home, Medicines, Store, Orders, Account).
  /// Text:  Links and active labels.
  static const primary = Color(0xFF0A7B6C);

  /// #E4F4F1. `brand/primary-soft`. Light teal.
  /// Used on every section (1–9).
  /// Medicine visual tile behind the pill illustration (Today, Medicines),
  /// selected chip / option backgrounds, soft icon circles.
  static const primarySoft = Color(0xFFE4F4F1);

  // ===========================================================================
  // BACKGROUNDS & SURFACES
  // ===========================================================================

  /// #F6F8FA. `bg/app`. Default screen background (Scaffold), all sections.
  static const bgApp = Color(0xFFF6F8FA);

  /// #FFFFFF. `bg/card`. Cards, list groups, day chips in the week strip,
  /// bottom nav, bottom sheets (Missed dose sheet, Assistant sheet).
  static const bgCard = Color(0xFFFFFFFF);

  /// #EEF2F5. `bg/muted`. Muted fills: search bar, inactive chips, icon
  /// buttons, loading skeletons. Bound in every section.
  static const bgMuted = Color(0xFFEEF2F5);

  // ===========================================================================
  // TEXT
  // ===========================================================================

  /// #0E1B2C. `text/primary`. Main text: titles, medicine names, values.
  static const textPrimary = Color(0xFF0E1B2C);

  /// #5A6878. `text/secondary`. Meta and caption text: "8:00 AM · 1 tablet",
  /// section overlines ("MORNING", "AFTERNOON", "NIGHT"), inactive
  /// bottom-nav labels, helper text.
  static const textSecondary = Color(0xFF5A6878);

  /// #FFFFFF. `text/on-brand`. Text/icons on [primary] (button labels,
  /// selected day "Sun 22").
  static const onPrimary = Color(0xFFFFFFFF);

  // ===========================================================================
  // BORDERS
  // ===========================================================================

  /// #E1E7ED. `border/default`. Input borders, dividers between list rows
  /// (e.g. between "Atorvastatin" and "Cough syrup" on Today), top border
  /// of the bottom nav.
  static const border = Color(0xFFE1E7ED);

  // ===========================================================================
  // STATUS (always pair with an icon AND a word)
  // ===========================================================================

  /// #12805C. `status/taken`. "✓ Taken" on dose rows (Today).
  /// Bound in sections 2, 3, 4, 7, 9.
  static const statusTaken = Color(0xFF12805C);

  /// #C62F43. `status/missed`. Missed doses and error states.
  /// Bound in sections 2, 3, 4, 8, 9. Also use as the error colour.
  static const statusMissed = Color(0xFFC62F43);

  /// #9A5200. `status/upcoming`. "⏱ Upcoming" on dose rows (Today).
  /// Bound in sections 2, 3, 4, 7, 8, 9.
  static const statusUpcoming = Color(0xFF9A5200);

  /// #1D5FD1. `status/info`. Defined in Foundations but not bound on any
  /// mobile screen yet. Use for neutral info banners/badges.
  static const statusInfo = Color(0xFF1D5FD1);

  // ===========================================================================
  // EMERGENCY
  // ===========================================================================

  /// #FDECEE. `emergency/bg`. Emergency card background.
  /// Bound in sections 4 (Family & Safety) and 8 (Elder · Emergency).
  static const emergencyBg = Color(0xFFFDECEE);

  /// #B42336. `emergency/text`. Text/icons on [emergencyBg].
  /// Bound in sections 4 and 8.
  static const emergencyText = Color(0xFFB42336);

  // ===========================================================================
  // ACCENTS (no mode variants in Figma, same in every mode)
  // ===========================================================================

  /// #E8590C. `accent/offer`. ORANGE IS FOR OFFERS ONLY.
  /// Discount badges / offer highlights. Bound in sections 2, 6, 7.
  static const accentOffer = Color(0xFFE8590C);

  /// #FFF0E5. `accent/offer-soft`. Offer banner / badge background.
  /// Sections: 2, 6, 9.
  static const accentOfferSoft = Color(0xFFFFF0E5);

  /// #F5A524. `accent/rating`. Rating stars. Bound in sections 6, 7 (Store).
  static const accentRating = Color(0xFFF5A524);

  // ===========================================================================
  // SHADOW / OVERLAY
  // ===========================================================================

  /// #0E1B2C @ 6%. `Elevation/Card` drop shadow color. See AppShadows.card.
  static const shadowCard = Color(0x0F0E1B2C);

  /// #0E1B2C @ 10%. `Elevation/Raised` drop shadow color: cards that float
  /// over a picture (the intro animation cards). See AppShadows.raised.
  static const shadowRaised = Color(0x1A0E1B2C);

  /// #000000 @ 40%. Scrim behind bottom sheets (Missed dose sheet,
  /// Assistant sheet) and dialogs. Not a Figma variable.
  static const overlay = Color(0x66000000);
}

/// The colour tokens for ONE mode. Registered on [ThemeData.extensions] by
/// [AppTheme], so widgets automatically follow Standard / Elder /
/// High contrast. Read it with `context.colors`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.bgApp,
    required this.bgCard,
    required this.bgMuted,
    required this.primary,
    required this.primarySoft,
    required this.textPrimary,
    required this.textSecondary,
    required this.onPrimary,
    required this.border,
    required this.statusTaken,
    required this.statusMissed,
    required this.statusUpcoming,
    required this.statusInfo,
    required this.emergencyBg,
    required this.emergencyText,
  });

  final Color bgApp;
  final Color bgCard;
  final Color bgMuted;
  final Color primary;
  final Color primarySoft;
  final Color textPrimary;
  final Color textSecondary;
  final Color onPrimary;
  final Color border;
  final Color statusTaken;
  final Color statusMissed;
  final Color statusUpcoming;
  final Color statusInfo;
  final Color emergencyBg;
  final Color emergencyText;

  // Accents have no mode variants in Figma.
  Color get accentOffer => AppColors.accentOffer;
  Color get accentOfferSoft => AppColors.accentOfferSoft;
  Color get accentRating => AppColors.accentRating;

  /// Default mode. Same values as [AppColors].
  static const standard = AppPalette(
    bgApp: AppColors.bgApp,
    bgCard: AppColors.bgCard,
    bgMuted: AppColors.bgMuted,
    primary: AppColors.primary,
    primarySoft: AppColors.primarySoft,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    onPrimary: AppColors.onPrimary,
    border: AppColors.border,
    statusTaken: AppColors.statusTaken,
    statusMissed: AppColors.statusMissed,
    statusUpcoming: AppColors.statusUpcoming,
    statusInfo: AppColors.statusInfo,
    emergencyBg: AppColors.emergencyBg,
    emergencyText: AppColors.emergencyText,
  );

  /// Elder mode (section 8: Elder · Today / Alarm / Add medicine /
  /// Emergency). Darker, higher-contrast colours (7:1 body text) on a
  /// white screen, and a visible grey-teal border.
  static const elder = AppPalette(
    bgApp: Color(0xFFFFFFFF),
    bgCard: Color(0xFFFFFFFF),
    bgMuted: Color(0xFFE3EFEC),
    primary: Color(0xFF094F42),
    primarySoft: Color(0xFFCFE8E1),
    textPrimary: Color(0xFF0A1412),
    textSecondary: Color(0xFF34443F),
    onPrimary: Color(0xFFFFFFFF),
    border: Color(0xFF8FA39E),
    statusTaken: Color(0xFF0C5A21),
    statusMissed: Color(0xFF861414),
    statusUpcoming: Color(0xFF6E4200),
    statusInfo: Color(0xFF0F4F9A),
    emergencyBg: Color(0xFFFBD9D5),
    emergencyText: Color(0xFF8A1111),
  );

  /// High contrast mode (section 8: High contrast · Today).
  /// Black text and black borders on white; soft fills become white, so
  /// cards are separated by the black [border] instead of tint.
  static const highContrast = AppPalette(
    bgApp: Color(0xFFFFFFFF),
    bgCard: Color(0xFFFFFFFF),
    bgMuted: Color(0xFFEDEDED),
    primary: Color(0xFF004D40),
    primarySoft: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF000000),
    textSecondary: Color(0xFF1A1A1A),
    onPrimary: Color(0xFFFFFFFF),
    border: Color(0xFF000000),
    statusTaken: Color(0xFF0A5A1D),
    statusMissed: Color(0xFF8B0000),
    statusUpcoming: Color(0xFF6B3F00),
    statusInfo: Color(0xFF0A3C7A),
    emergencyBg: Color(0xFFFFFFFF),
    emergencyText: Color(0xFF7F0000),
  );

  @override
  AppPalette copyWith({
    Color? bgApp,
    Color? bgCard,
    Color? bgMuted,
    Color? primary,
    Color? primarySoft,
    Color? textPrimary,
    Color? textSecondary,
    Color? onPrimary,
    Color? border,
    Color? statusTaken,
    Color? statusMissed,
    Color? statusUpcoming,
    Color? statusInfo,
    Color? emergencyBg,
    Color? emergencyText,
  }) {
    return AppPalette(
      bgApp: bgApp ?? this.bgApp,
      bgCard: bgCard ?? this.bgCard,
      bgMuted: bgMuted ?? this.bgMuted,
      primary: primary ?? this.primary,
      primarySoft: primarySoft ?? this.primarySoft,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      onPrimary: onPrimary ?? this.onPrimary,
      border: border ?? this.border,
      statusTaken: statusTaken ?? this.statusTaken,
      statusMissed: statusMissed ?? this.statusMissed,
      statusUpcoming: statusUpcoming ?? this.statusUpcoming,
      statusInfo: statusInfo ?? this.statusInfo,
      emergencyBg: emergencyBg ?? this.emergencyBg,
      emergencyText: emergencyText ?? this.emergencyText,
    );
  }

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      bgApp: l(bgApp, other.bgApp),
      bgCard: l(bgCard, other.bgCard),
      bgMuted: l(bgMuted, other.bgMuted),
      primary: l(primary, other.primary),
      primarySoft: l(primarySoft, other.primarySoft),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      onPrimary: l(onPrimary, other.onPrimary),
      border: l(border, other.border),
      statusTaken: l(statusTaken, other.statusTaken),
      statusMissed: l(statusMissed, other.statusMissed),
      statusUpcoming: l(statusUpcoming, other.statusUpcoming),
      statusInfo: l(statusInfo, other.statusInfo),
      emergencyBg: l(emergencyBg, other.emergencyBg),
      emergencyText: l(emergencyText, other.emergencyText),
    );
  }
}

extension AppPaletteContext on BuildContext {
  /// Colour tokens for the current mode (Standard / Elder / High contrast).
  AppPalette get colors =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.standard;
}
