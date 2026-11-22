import 'package:flutter/material.dart';

import '../../constants/assets_const.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_styles.dart';
import 'app_buttons.dart';

/// Screen header.
///
/// - [AppHeader]: back button + title, for sub-screens.
/// - [AppHeader.large]: big title + optional trailing action, for tab roots.
/// - [AppHeader.custom]: generic `leading` / `middle` / `trailing` slots for
///   any other layout (e.g. the Home avatar + greeting + bell header), so new
///   header designs don't need new fields added here.
///
/// Pass it to `AppScaffold(header: ...)`.
class AppHeader extends StatelessWidget {
  /// Back button + title.
  ///
  /// Figma: back button 44×44 white, radius 16, icon 22 → 12px gap →
  /// title Text/Heading (18 SemiBold) `text/primary`.
  /// Used on: Medicine detail, Add medicine, Add · Scan result / Schedule /
  /// Review, Record detail, Language, Reminders, Voice assistant,
  /// Privacy and backup, Accessibility, Product detail, Cart, Checkout …
  const AppHeader({
    super.key,
    required String this.title,
    this.onBack,
    this.showBack,
    this.trailing,
  }) : leading = null,
       middle = null,
       spacing = AppSpacing.sm,
       _large = false;

  /// Big screen title + optional trailing action.
  ///
  /// Figma: Text/Title (22 Bold) `text/primary`.
  /// Used on: Today (calendar icon), My medicines ("+" button), Account,
  /// Records, Orders, Store home.
  const AppHeader.large({super.key, required String this.title, this.trailing})
    : onBack = null,
      showBack = false,
      leading = null,
      middle = null,
      spacing = AppSpacing.sm,
      _large = true;

  /// Any header layout, built from generic slots.
  ///
  /// [leading] and [trailing] are placed at the edges, [middle] fills the
  /// remaining space (via `Expanded`), and [spacing] is the gap on either
  /// side of [middle]. Any of the three can be omitted.
  ///
  /// e.g. the Home header (avatar 40 → "Good morning" caption above the
  /// user's name → bell):
  /// ```dart
  /// AppHeader.custom(
  ///   leading: const AppAvatar(name: 'Noyon'),
  ///   middle: Column(
  ///     crossAxisAlignment: .start,
  ///     mainAxisSize: .min,
  ///     children: [
  ///       Text('Good morning', style: AppTextStyles.caption
  ///           .copyWith(color: context.colors.textSecondary)),
  ///       Text('Noyon', style: AppTextStyles.heading),
  ///     ],
  ///   ),
  ///   trailing: AppIconButton(icon: AppAssets.icons.bell, onSimplePressed: ...),
  /// )
  /// ```
  const AppHeader.custom({
    super.key,
    this.leading,
    this.middle,
    this.trailing,
    this.spacing = AppSpacing.sm,
  }) : title = null,
       onBack = null,
       showBack = null,
       _large = false;

  final String? title;

  /// Defaults to `Navigator.maybePop`. [AppHeader] (back + title) only.
  final VoidCallback? onBack;

  /// Whether to show the back button. Defaults to `null`, which shows it
  /// only when there's a previous route to pop back to (via
  /// `Navigator.canPop`) — e.g. hidden automatically on tab-root screens.
  /// Pass `true`/`false` to override. [AppHeader] (back + title) only.
  final bool? showBack;

  /// [AppHeader.custom] only: widget at the left edge.
  final Widget? leading;

  /// Widget on the right (e.g. a "…" or "+" [AppIconButton]).
  final Widget? trailing;

  /// [AppHeader.custom] only: fills the space between [leading] and
  /// [trailing].
  final Widget? middle;

  /// Gap between the parts.
  final double spacing;

  final bool _large;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    if (title == null) {
      return Row(
        children: [
          if (leading != null) ...[leading!, SizedBox(width: spacing)],
          if (middle != null) Expanded(child: middle!) else const Spacer(),
          if (trailing != null) ...[SizedBox(width: spacing), trailing!],
        ],
      );
    }

    final canGoBack = !_large && (showBack ?? Navigator.canPop(context));
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.minTap),
      child: Row(
        children: [
          if (canGoBack) ...[
            AppIconButton(
              icon: AppAssets.icons.back,
              onSimplePressed: onBack ?? () => Navigator.maybePop(context),
            ),
            SizedBox(width: spacing),
          ],
          Expanded(
            child: Text(
              title!,
              style: (_large ? AppTextStyles.title : AppTextStyles.heading)
                  .copyWith(color: c.textPrimary),
              maxLines: 1,
              overflow: .ellipsis,
            ),
          ),
          if (trailing != null) ...[SizedBox(width: spacing), trailing!],
        ],
      ),
    );
  }
}
