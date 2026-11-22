import 'package:flutter/material.dart';

import '../../constants/assets_const.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/app_svg.dart';

/// Search input with an optional voice (mic) button.
///
/// Figma "Search bar": h48, fill `bg/card`, border 1 `border/default`,
/// radius 14, padding 16, search icon 20 → 12px gap → Text/Body
/// placeholder `text/secondary` → mic icon 20 `brand/primary`.
/// Used on: Store home ("Search medicines, brands, health products"),
/// My medicines ("Search my medicines"), Language ("Search language"),
/// Search results.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    this.hint = 'Search',
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.onMicTap,
    this.onTap,
    this.readOnly = false,
    this.autofocus = false,
  });

  final String hint;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Shows the mic button when non-null (voice search via the assistant).
  final VoidCallback? onMicTap;

  /// With [readOnly], turns the bar into a button that opens the search
  /// screen (Store home → Search results).
  final VoidCallback? onTap;
  final bool readOnly;
  final bool autofocus;

  static const double height = 48;

  OutlineInputBorder _border(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: AppRadius.cardRadius,
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Elder mode: Text/Elder/Body (22 pt).
    final textStyle = context.isElderMode
        ? context.text.elderBody
        : context.text.body;

    // No fixed height: 12 + 24 (Text/Body line) + 12 = the Figma 48, and
    // the bar can still grow when the text gets bigger (large system font,
    // Elder mode) instead of squashing the text.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: height),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        onTap: onTap,
        readOnly: readOnly,
        autofocus: autofocus,
        textInputAction: .search,
        textAlignVertical: .center,
        cursorColor: c.primary,
        style: textStyle.copyWith(color: c.textPrimary),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: c.bgCard,
          hintText: hint,
          hintMaxLines: 1,
          hintStyle: textStyle.copyWith(color: c.textSecondary),
          contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.md,
              right: AppSpacing.sm,
            ),
            child: AppSvg.icon(
              AppAssets.icons.search,
              size: 20,
              color: c.textSecondary,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 20,
            minHeight: 20,
          ),
          suffixIcon: onMicTap == null
              ? null
              : InkResponse(
                  onTap: onMicTap,
                  radius: 20,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: AppSpacing.sm,
                      right: AppSpacing.md,
                    ),
                    child: AppSvg.icon(
                      AppAssets.icons.mic,
                      size: 20,
                      color: c.primary,
                    ),
                  ),
                ),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 20,
            minHeight: 20,
          ),
          enabledBorder: _border(c.border),
          focusedBorder: _border(c.primary, width: 2),
        ),
      ),
    );
  }
}
