import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_styles.dart';
import 'app_buttons.dart';

/// Shared dialog / bottom-sheet helpers. Barrier colour, radius and sheet
/// background come from [AppTheme] (`dialogTheme`, `bottomSheetTheme`), so
/// no call site has to know those values.
class AppDialogs {
  AppDialogs._();

  /// Yes / no confirmation. Returns `true` when confirmed.
  ///
  /// Buttons are stacked full width (one main action per screen, Handoff
  /// notes): confirm on top, cancel below as an outline button.
  /// Used on: Delete all my data, Log out, Remove medicine.
  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    String cancelLabel = 'Cancel',
    String confirmLabel = 'Confirm',
    bool isDestructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final c = dialogContext.colors;
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: .min,
              crossAxisAlignment: .stretch,
              children: [
                Text(
                  title,
                  style: AppTextStyles.heading.copyWith(color: c.textPrimary),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  message,
                  style: AppTextStyles.body.copyWith(color: c.textSecondary),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (isDestructive)
                  AppDangerButton(
                    label: confirmLabel,
                    onSimplePressed: () =>
                        Navigator.of(dialogContext).pop(true),
                  )
                else
                  AppPrimaryButton(
                    label: confirmLabel,
                    onSimplePressed: () =>
                        Navigator.of(dialogContext).pop(true),
                  ),
                const SizedBox(height: AppSpacing.sm),
                AppOutlineButton(
                  label: cancelLabel,
                  onSimplePressed: () => Navigator.of(dialogContext).pop(false),
                ),
              ],
            ),
          ),
        );
      },
    );
    return result ?? false;
  }

  /// Modal bottom sheet with the design's padding.
  ///
  /// Figma: fill `bg/card`, top radius 24, drag handle, padding 20,
  /// overlay #000 @ 40%.
  /// Used on: Missed dose sheet, Assistant sheet.
  static Future<T?> sheet<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    bool isScrollControlled = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      useSafeArea: true,
      builder: (sheetContext) => SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screen,
            0,
            AppSpacing.screen,
            MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: builder(sheetContext),
        ),
      ),
    );
  }
}
