import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_dimens.dart';
import 'app_text_styles.dart';

/// The 3 modes from Figma Foundations. Selected on Settings → Accessibility.
enum AppThemeMode { standard, elder, highContrast }

/// App-wide ThemeData, one per mode and script.
///
///   MaterialApp(theme: AppTheme.of(mode, script: language.script))
///
/// Each theme registers the matching [AppPalette] and [AppTypography] as
/// extensions, so `context.colors` and `context.text` return the right
/// tokens. Also fixes the Material 3 default of tinting dialogs, sheets and
/// cards with colorScheme.primary.
class AppTheme {
  AppTheme._();

  static ThemeData get standard => of(AppThemeMode.standard);

  static ThemeData get elder => of(AppThemeMode.elder);

  static ThemeData get highContrast => of(AppThemeMode.highContrast);

  /// [script] comes from the app language (Bangla, Hindi and Arabic get
  /// taller, and for Bangla / Hindi larger, text; see [AppTypography]).
  static ThemeData of(AppThemeMode mode, {AppScript script = AppScript.latin}) {
    final elder = mode == AppThemeMode.elder;
    final type = AppTypography.of(script, elder: elder);
    return switch (mode) {
      AppThemeMode.standard => _build(
        AppPalette.standard,
        type,
        _standardText(type),
        AppSizes.buttonHeight,
        script,
      ),
      AppThemeMode.elder => _build(
        AppPalette.elder,
        type,
        _elderText(type),
        AppSizes.buttonHeightElder,
        script,
      ),
      AppThemeMode.highContrast => _build(
        AppPalette.highContrast,
        type,
        _standardText(type),
        AppSizes.buttonHeight,
        script,
      ),
    };
  }

  // Figma Text/* styles → Material TextTheme slots, so built-in widgets
  // (AppBar, ListTile, buttons, dialogs) pick up the design type.
  static TextTheme _standardText(AppTypography t) => TextTheme(
    displayLarge: t.headline,
    displayMedium: t.display,
    headlineMedium: t.display,
    titleLarge: t.title,
    titleMedium: t.heading,
    titleSmall: t.bodyStrong,
    bodyLarge: t.body,
    bodyMedium: t.body, // default for Text()
    bodySmall: t.caption,
    labelLarge: t.button,
    labelMedium: t.label,
    labelSmall: t.overline,
  );

  static TextTheme _elderText(AppTypography t) => TextTheme(
    displayLarge: t.headline,
    displayMedium: t.elderTitle,
    headlineMedium: t.elderTitle,
    titleLarge: t.elderTitle,
    titleMedium: t.elderStrong,
    titleSmall: t.elderStrong,
    bodyLarge: t.elderBody,
    bodyMedium: t.elderBody,
    bodySmall: t.elderLabel,
    labelLarge: t.elderButton,
    labelMedium: t.elderLabel,
    labelSmall: t.elderLabel,
  );

  static ThemeData _build(
    AppPalette c,
    AppTypography type,
    TextTheme text,
    double buttonHeight,
    AppScript script,
  ) {
    final fallback = AppFonts.fallbackFor(script);
    final textTheme = text.apply(
      fontFamily: AppFonts.main,
      fontFamilyFallback: fallback,
      bodyColor: c.textPrimary,
      displayColor: c.textPrimary,
    );
    const radius = BorderRadius.all(Radius.circular(AppRadius.md));

    return ThemeData(
      useMaterial3: true,
      brightness: .light,
      fontFamily: AppFonts.main,
      fontFamilyFallback: fallback,
      scaffoldBackgroundColor: c.bgApp,
      textTheme: textTheme,
      extensions: [c, type],

      colorScheme: ColorScheme.fromSeed(
        seedColor: c.primary,
        brightness: .light,
        primary: c.primary,
        onPrimary: c.onPrimary,
        primaryContainer: c.primarySoft,
        onPrimaryContainer: c.primary,
        surface: c.bgCard,
        onSurface: c.textPrimary,
        onSurfaceVariant: c.textSecondary,
        surfaceContainerHighest: c.bgMuted,
        outline: c.border,
        outlineVariant: c.border,
        error: c.statusMissed,
        onError: c.onPrimary,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: c.bgApp,
        foregroundColor: c.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),

      cardTheme: CardThemeData(
        color: c.bgCard,
        surfaceTintColor: Colors.transparent,
        // Figma uses a soft shadow (AppShadows.card) that Material elevation
        // can't match; use a Container with AppShadows.card for exact cards.
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(borderRadius: radius),
      ),

      dividerTheme: DividerThemeData(color: c.border, thickness: 1, space: 1),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: c.onPrimary,
          minimumSize: Size.fromHeight(buttonHeight),
          textStyle: textTheme.labelLarge,
          shape: const RoundedRectangleBorder(borderRadius: radius),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.primary,
          minimumSize: Size.fromHeight(buttonHeight),
          textStyle: textTheme.labelLarge,
          side: BorderSide(color: c.border),
          shape: const RoundedRectangleBorder(borderRadius: radius),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.primary,
          minimumSize: const Size(AppSizes.minTap, AppSizes.minTap),
          textStyle: textTheme.labelLarge,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.bgCard,
        hintStyle: textTheme.bodyLarge?.copyWith(color: c.textSecondary),
        labelStyle: textTheme.labelMedium?.copyWith(color: c.textSecondary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: c.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: c.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: c.statusMissed),
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.bgCard,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => textTheme.labelMedium?.copyWith(
            color: s.contains(WidgetState.selected)
                ? c.primary
                : c.textSecondary,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? c.primary
                : c.textSecondary,
          ),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: c.bgCard,
        surfaceTintColor: Colors.transparent,
        barrierColor: AppColors.overlay,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.xl)),
        ),
        titleTextStyle: textTheme.titleMedium,
        contentTextStyle: textTheme.bodyMedium,
      ),

      // Missed dose sheet, Assistant sheet.
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.bgCard,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: AppColors.overlay,
        showDragHandle: true,
        dragHandleColor: c.border,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.primary,
        circularTrackColor: c.primarySoft,
        linearTrackColor: c.primarySoft,
      ),
    );
  }
}
