import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import 'app_loading_indicator.dart';

/// Base screen layout used by every mobile screen.
///
/// Figma layout: status bar (62) → header (pt 4, pb 12) → content,
/// 20px horizontal screen padding (Handoff notes → "Device and grid").
///
/// Background defaults to `bg/app` (#F6F8FA) for the current mode.
/// Pass `context.colors.primary` for the teal Splash and Alarm screens.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.body,
    this.header,
    this.backgroundColor,
    this.bottomBar,
    this.floatingActionButton,
    this.padding = AppSpacing.screenPadding,
    this.headerPadding = const EdgeInsets.fromLTRB(
      AppSpacing.screen,
      AppSpacing.xxs,
      AppSpacing.screen,
      AppSpacing.sm,
    ),
    this.resizeToAvoidBottomInset = true,
    this.isUnfocus = true,
    this.isLoading = false,
    this.showLoadingOverlay = true,
    this.loadingLabel,
  });

  final Widget body;

  /// Usually [AppHeader].
  final Widget? header;

  /// Defaults to `context.colors.bgApp`.
  final Color? backgroundColor;

  /// [AppBottomNavBar] or [BottomActionBar].
  final Widget? bottomBar;
  final Widget? floatingActionButton;
  final EdgeInsets padding;
  final EdgeInsets headerPadding;
  final bool resizeToAvoidBottomInset;

  /// Tap outside a text field to close the keyboard.
  final bool isUnfocus;
  final bool isLoading;
  final bool showLoadingOverlay;

  /// Text under the page spinner, e.g. "Loading your medicines…".
  /// Elder mode shows "Loading…" when null.
  final String? loadingLabel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor ?? context.colors.bgApp,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      bottomNavigationBar: bottomBar,
      floatingActionButton: floatingActionButton,
      body: Stack(
        children: [
          IgnorePointer(
            ignoring: isLoading,
            child: GestureDetector(
              behavior: .translucent,
              onTap: isUnfocus ? () => FocusScope.of(context).unfocus() : null,
              child: SafeArea(
                bottom: bottomBar == null,
                child: Column(
                  crossAxisAlignment: .stretch,
                  children: [
                    if (header != null)
                      Padding(padding: headerPadding, child: header),
                    Expanded(
                      child: Padding(padding: padding, child: body),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Touches are blocked at once (IgnorePointer above), but the
          // loader itself waits 300 ms and stays ≥ 500 ms (Loading spec).
          Positioned.fill(
            child: IgnorePointer(
              child: AppDelayedVisibility(
                visible: isLoading,
                child: ColoredBox(
                  color: showLoadingOverlay
                      ? AppColors.overlay
                      : Colors.transparent,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: context.colors.bgCard,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: AppLoadingIndicator(label: loadingLabel),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
