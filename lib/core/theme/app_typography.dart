import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_text_styles.dart';

/// The writing system of the app language. It decides the fallback font
/// order and how much room the text needs.
///
/// | Script       | App languages            | Font                  |
/// |--------------|--------------------------|-----------------------|
/// | `latin`      | English, Español, Français | Plus Jakarta Sans   |
/// | `bengali`    | বাংলা                    | Noto Sans Bengali     |
/// | `devanagari` | हिन्दी                   | Noto Sans Devanagari  |
/// | `arabic`     | العربية (right-to-left)  | Noto Sans Arabic      |
enum AppScript {
  latin,
  bengali,
  devanagari,
  arabic;

  /// Bangla, Hindi and Arabic have tall marks above and below the line.
  bool get isTall => this != latin;
}

/// The app's text styles for the current language and mode: the Figma
/// "Text/*" styles ([AppTextStyles]) adjusted for the script.
///
///   Text('Today', style: context.text.title)
///   Text('8:00 AM', style: context.text.caption.copyWith(color: c.textSecondary))
///
/// Registered on [ThemeData.extensions] by [AppTheme], like [AppPalette].
/// Use `context.text.x` in widgets instead of `AppTextStyles.x`, so the
/// localisation rules below apply everywhere.
///
/// Localisation rules (design team):
/// - Bangla, Hindi, Arabic: line height [tallLineHeight] (1.6) so marks
///   above and below the line aren't clipped in buttons and list rows.
/// - Bangla, Hindi: text 1 px (≤ 14 pt styles) or 2 px larger, 3 px larger
///   in Elder mode. Medicine instructions must stay readable.
/// - Bangla, Hindi, Arabic: no letter spacing (it breaks the letter joins).
///   Never use italic for these scripts.
@immutable
class AppTypography extends ThemeExtension<AppTypography> {
  const AppTypography({
    required this.headline,
    required this.display,
    required this.title,
    required this.heading,
    required this.price,
    required this.body,
    required this.bodyStrong,
    required this.button,
    required this.label,
    required this.caption,
    required this.overline,
    required this.elderTitle,
    required this.elderBody,
    required this.elderStrong,
    required this.elderButton,
    required this.elderLabel,
  });

  /// English, Spanish, French: the Figma styles unchanged.
  static const latin = AppTypography(
    headline: AppTextStyles.headline,
    display: AppTextStyles.display,
    title: AppTextStyles.title,
    heading: AppTextStyles.heading,
    price: AppTextStyles.price,
    body: AppTextStyles.body,
    bodyStrong: AppTextStyles.bodyStrong,
    button: AppTextStyles.button,
    label: AppTextStyles.label,
    caption: AppTextStyles.caption,
    overline: AppTextStyles.overline,
    elderTitle: AppTextStyles.elderTitle,
    elderBody: AppTextStyles.elderBody,
    elderStrong: AppTextStyles.elderStrong,
    elderButton: AppTextStyles.elderButton,
    elderLabel: AppTextStyles.elderLabel,
  );

  /// Line height for Bangla, Hindi and Arabic (design rule: 1.5–1.6).
  static const double tallLineHeight = 1.6;

  /// Styles for [script]. [elder] is true in the Elder colour mode.
  factory AppTypography.of(AppScript script, {bool elder = false}) {
    if (!script.isTall) return latin;
    return latin._map((s) => adjust(s, script, elder: elder));
  }

  /// Applies the localisation rules to one style. Public for tests.
  static TextStyle adjust(TextStyle s, AppScript script, {bool elder = false}) {
    if (!script.isTall) return s;
    final size = s.fontSize! + sizeIncrease(script, s.fontSize!, elder: elder);
    return s.copyWith(
      fontSize: size,
      height: math.max(s.height ?? 0, tallLineHeight),
      letterSpacing: 0,
      fontStyle: FontStyle.normal,
      fontFamilyFallback: AppFonts.fallbackFor(script),
    );
  }

  /// Extra points for Bangla and Hindi. Arabic keeps the Figma sizes.
  static double sizeIncrease(
    AppScript script,
    double fontSize, {
    bool elder = false,
  }) {
    if (script != AppScript.bengali && script != AppScript.devanagari) {
      return 0;
    }
    if (elder) return 3;
    return fontSize <= 14 ? 1 : 2;
  }

  final TextStyle headline;
  final TextStyle display;
  final TextStyle title;
  final TextStyle heading;
  final TextStyle price;
  final TextStyle body;
  final TextStyle bodyStrong;
  final TextStyle button;
  final TextStyle label;
  final TextStyle caption;
  final TextStyle overline;
  final TextStyle elderTitle;
  final TextStyle elderBody;
  final TextStyle elderStrong;
  final TextStyle elderButton;
  final TextStyle elderLabel;

  AppTypography _map(TextStyle Function(TextStyle) f) => AppTypography(
    headline: f(headline),
    display: f(display),
    title: f(title),
    heading: f(heading),
    price: f(price),
    body: f(body),
    bodyStrong: f(bodyStrong),
    button: f(button),
    label: f(label),
    caption: f(caption),
    overline: f(overline),
    elderTitle: f(elderTitle),
    elderBody: f(elderBody),
    elderStrong: f(elderStrong),
    elderButton: f(elderButton),
    elderLabel: f(elderLabel),
  );

  /// Every style, in field order (for tests and [lerp]).
  List<TextStyle> get all => [
    headline,
    display,
    title,
    heading,
    price,
    body,
    bodyStrong,
    button,
    label,
    caption,
    overline,
    elderTitle,
    elderBody,
    elderStrong,
    elderButton,
    elderLabel,
  ];

  @override
  AppTypography copyWith({
    TextStyle? headline,
    TextStyle? display,
    TextStyle? title,
    TextStyle? heading,
    TextStyle? price,
    TextStyle? body,
    TextStyle? bodyStrong,
    TextStyle? button,
    TextStyle? label,
    TextStyle? caption,
    TextStyle? overline,
    TextStyle? elderTitle,
    TextStyle? elderBody,
    TextStyle? elderStrong,
    TextStyle? elderButton,
    TextStyle? elderLabel,
  }) {
    return AppTypography(
      headline: headline ?? this.headline,
      display: display ?? this.display,
      title: title ?? this.title,
      heading: heading ?? this.heading,
      price: price ?? this.price,
      body: body ?? this.body,
      bodyStrong: bodyStrong ?? this.bodyStrong,
      button: button ?? this.button,
      label: label ?? this.label,
      caption: caption ?? this.caption,
      overline: overline ?? this.overline,
      elderTitle: elderTitle ?? this.elderTitle,
      elderBody: elderBody ?? this.elderBody,
      elderStrong: elderStrong ?? this.elderStrong,
      elderButton: elderButton ?? this.elderButton,
      elderLabel: elderLabel ?? this.elderLabel,
    );
  }

  @override
  AppTypography lerp(AppTypography? other, double t) {
    if (other == null) return this;
    final a = all;
    final b = other.all;
    TextStyle at(int i) => TextStyle.lerp(a[i], b[i], t)!;
    var i = 0;
    return _map((_) => at(i++));
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AppTypography) return false;
    final a = all;
    final b = other.all;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(all);
}

extension AppTypographyContext on BuildContext {
  /// Text styles for the current language and mode. Falls back to the
  /// Figma (Latin) styles outside an [AppTheme].
  AppTypography get text =>
      Theme.of(this).extension<AppTypography>() ?? AppTypography.latin;
}
