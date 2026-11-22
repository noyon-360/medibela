import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import 'app_buttons.dart';

/// Fixed bottom bar holding the screen's main action.
///
/// Figma: fill `bg/card`, top border 1 `border/default`,
/// padding 16 top / 20 horizontal (home indicator below).
/// Used on: Language, Intro 1–3, Who is it for, Permissions, Safety note,
/// Choose assistant, Account (onboarding), Add · Scan result / Schedule /
/// Review, Medicine detail (Edit + Reorder), Dose taken, Cart, Checkout.
///
/// Pass it to `AppScaffold(bottomBar: ...)`.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({
    super.key,
    this.label,
    this.onSimplePressed,
    this.onAsyncPressed,
    this.onValidate,
    this.child,
  }) : assert(
         label != null || child != null,
         'Provide either a label or a child',
       );

  /// Shortcut: builds an [AppPrimaryButton] with this label.
  final String? label;

  /// Sync action (navigation, local state). Ignored while loading.
  final VoidCallback? onSimplePressed;

  /// Async action (API call). Button manages its own loading animation.
  final Future<void> Function()? onAsyncPressed;
  final bool Function()? onValidate;

  /// Custom content, e.g. two stacked buttons (Permissions: "Allow and
  /// continue" + "Not now") or two side by side (Medicine detail:
  /// "Edit" + "Reorder"). Overrides [label].
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgCard,
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.md,
            AppSpacing.screen,
            0,
          ),
          child:
              child ??
              AppPrimaryButton(
                label: label!,
                onSimplePressed: onSimplePressed,
                onAsyncPressed: onAsyncPressed,
                onValidate: onValidate,
              ),
        ),
      ),
    );
  }
}
