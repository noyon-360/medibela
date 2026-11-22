import 'dart:async';

import 'package:flutter/material.dart';

import '../../constants/assets_const.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/app_svg.dart';
import 'app_loading_indicator.dart';

/// What a button shows while its [onAsyncPressed] future runs.
enum AppButtonLoader {
  /// Ring spinner (+ optional `loadingLabel`, e.g. "Saving…").
  /// Figma "Button loading". The default.
  spinner,

  /// Three pulsing dots. Figma "Inline dots": for small actions such as
  /// "Add to cart".
  dots,
}

/// The one loading treatment every button in this file shares.
///
/// Two ways to trigger a button:
/// - `onSimplePressed`: plain sync action (navigation, local state) — fires
///   immediately, no loader.
/// - `onAsyncPressed`: async action (API call). Follows the Figma
///   "Loading · Animation" spec:
///     • the button NEVER changes size; only its content swaps,
///     • it's locked straight away, but the loader only appears if the work
///       takes longer than 300 ms, and then stays at least 500 ms
///       (no flicker),
///     • the spinner turns once per second and stops on a whole turn,
///       then fades back to the label,
///     • Reduce motion: the spinner stays still (label still shows).
///   Errors are not caught here; they propagate to the caller after the
///   button has settled back, so screens can show their own error UI.
class _ActionSurface extends StatefulWidget {
  const _ActionSurface({
    required this.width,
    required this.height,
    required this.radius,
    required this.foreground,
    required this.onSimplePressed,
    required this.onAsyncPressed,
    required this.content,
    required this.spinnerSize,
    this.onValidate,
    this.fillColor,
    this.disabledFillColor,
    this.borderColor,
    this.borderWidth = 1,
    this.loader = AppButtonLoader.spinner,
    this.loadingLabel,
    this.labelStyle,
  });

  /// Pass `double.infinity` to fill the parent.
  final double width;
  final double height;
  final double radius;

  final Color? fillColor;

  /// Fill shown when neither callback is provided.
  final Color? disabledFillColor;
  final Color? borderColor;
  final double borderWidth;

  /// Label / icon / spinner colour.
  final Color foreground;

  final VoidCallback? onSimplePressed;
  final Future<void> Function()? onAsyncPressed;

  /// Synchronous pre-check run right before [onAsyncPressed]. Return
  /// `false` to cancel the tap silently (no loader, [onAsyncPressed] is not
  /// called) — for cheap local checks (e.g. "is the form valid?").
  final bool Function()? onValidate;

  /// Idle content (an icon, or an icon + label row).
  final Widget content;

  final AppButtonLoader loader;

  /// Text next to the spinner, e.g. "Saving…". Spinner only when null.
  final String? loadingLabel;
  final TextStyle? labelStyle;

  /// 20 (Standard) / 28 (Elder) for label buttons.
  final double spinnerSize;

  @override
  State<_ActionSurface> createState() => _ActionSurfaceState();
}

/// Where a button is in its async cycle.
enum _LoadPhase {
  /// Ready for taps.
  idle,

  /// Tapped and locked, but still inside the 300 ms delay: label shown.
  busy,

  /// Work is slow: loader shown (for at least 500 ms).
  loading,
}

/// Owns the controllers' lifecycle only. All UI state lives in the
/// [_phase] ValueNotifier, which the build listens to. No setState.
class _ActionSurfaceState extends State<_ActionSurface>
    with SingleTickerProviderStateMixin {
  /// Drives the spinner: one full turn per second while loading.
  late final AnimationController _rotation = AnimationController(
    vsync: this,
    duration: AppLoadingTiming.turn,
  );

  final ValueNotifier<_LoadPhase> _phase = ValueNotifier(_LoadPhase.idle);
  DateTime? _shownAt;
  Timer? _delay;

  @override
  void dispose() {
    _delay?.cancel();
    _rotation.dispose();
    _phase.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    if (_phase.value != _LoadPhase.idle) return;

    if (widget.onAsyncPressed == null) {
      widget.onSimplePressed?.call();
      return;
    }

    if (widget.onValidate != null && !widget.onValidate!()) return;

    _phase.value = _LoadPhase.busy;
    _delay = Timer(AppLoadingTiming.showDelay, () {
      if (!mounted) return;
      _shownAt = DateTime.now();
      _phase.value = _LoadPhase.loading;
      if (!context.reduceMotion) _rotation.repeat();
    });

    try {
      await widget.onAsyncPressed!();
    } finally {
      _delay?.cancel();
      if (mounted && _phase.value == _LoadPhase.loading) {
        // Minimum time shown: 500 ms.
        final shownFor = DateTime.now().difference(_shownAt!);
        final remaining = AppLoadingTiming.minShown - shownFor;
        if (!remaining.isNegative) await Future.delayed(remaining);

        // Stop on a whole turn (no visual snap), then fade out.
        if (mounted && _rotation.isAnimating) {
          await _rotation.animateTo(
            _rotation.value.ceilToDouble(),
            duration: AppLoadingTiming.stopOnTurn,
            curve: Curves.easeOut,
          );
        }
      }
      if (mounted) {
        _rotation
          ..stop()
          ..value = 0;
        _phase.value = _LoadPhase.idle;
      }
    }
  }

  Widget _buildLoader() {
    final fg = widget.foreground;

    if (widget.loader == AppButtonLoader.dots) {
      return AppLoadingDots(color: fg);
    }

    final spinner = AppSpinner(
      size: widget.spinnerSize,
      color: fg,
      trackColor: fg.withValues(alpha: 0.3),
      turns: _rotation,
    );
    if (widget.loadingLabel == null) return spinner;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        mainAxisSize: .min,
        children: [
          spinner,
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              widget.loadingLabel!,
              style: (widget.labelStyle ?? context.text.button).copyWith(
                color: fg,
              ),
              maxLines: 1,
              overflow: .ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final disabled =
        widget.onSimplePressed == null && widget.onAsyncPressed == null;
    final fill = disabled
        ? (widget.disabledFillColor ?? widget.fillColor)
        : widget.fillColor;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(widget.radius),
      side: widget.borderColor == null
          ? BorderSide.none
          : BorderSide(color: widget.borderColor!, width: widget.borderWidth),
    );

    // Only this subtree rebuilds when the phase changes.
    return ValueListenableBuilder(
      valueListenable: _phase,
      builder: (context, phase, _) {
        final busy = phase != _LoadPhase.idle;
        final showLoader = phase == _LoadPhase.loading;

        return Semantics(
          button: true,
          enabled: !disabled && !busy,
          // Screen readers hear "Saving…" while it's busy.
          value: showLoader ? (widget.loadingLabel ?? 'Loading') : null,
          child: SizedBox(
            width: widget.width.isFinite ? widget.width : double.infinity,
            height: widget.height,
            child: Material(
              color: fill ?? Colors.transparent,
              shape: shape,
              clipBehavior: .antiAlias,
              child: InkWell(
                onTap: (disabled || busy) ? null : _handleTap,
                splashColor: widget.foreground.withAlpha(38),
                highlightColor: widget.foreground.withAlpha(20),
                child: Center(
                  child: AnimatedSwitcher(
                    duration: AppLoadingTiming.fade,
                    child: showLoader
                        ? KeyedSubtree(
                            key: const ValueKey('loader'),
                            child: _buildLoader(),
                          )
                        : KeyedSubtree(
                            key: const ValueKey('content'),
                            child: widget.content,
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Button size + label style for the current mode.
///
/// Reads the height that [AppTheme] puts on `filledButtonTheme`
/// (Standard / High contrast 52, Elder 64), so every button here switches to
/// the Figma "Button · Elder" spec automatically when Elder mode is on.
class _ButtonSpec {
  const _ButtonSpec._(this.height, this.isElder, this.label);

  factory _ButtonSpec.of(BuildContext context) {
    final elder = context.isElderMode;
    return _ButtonSpec._(
      context.buttonHeight,
      elder,
      elder ? context.text.elderButton : context.text.button,
    );
  }

  final double height;

  /// Elder mode: 64 tall, Text/Elder/Button (24 Bold), 2px outline border,
  /// 28 px spinner.
  final bool isElder;

  /// Text/Button, or Text/Elder/Button in Elder mode.
  final TextStyle label;
  double get iconSize => isElder ? 26 : 20;

  /// Figma "Button loading": 20 px, Elder 28 px.
  double get spinnerSize => isElder ? 28 : 20;
}

/// Shared body for the four Figma "Button" styles below.
class _AppLabelButton extends StatelessWidget {
  const _AppLabelButton({
    required this.label,
    required this.onSimplePressed,
    required this.onAsyncPressed,
    required this.onValidate,
    required this.icon,
    required this.width,
    required this.height,
    required this.fillColor,
    required this.labelColor,
    required this.loader,
    required this.loadingLabel,
    this.disabledFillColor,
    this.borderColor,
    this.borderWidth = 1,
  });

  final String label;
  final VoidCallback? onSimplePressed;
  final Future<void> Function()? onAsyncPressed;
  final bool Function()? onValidate;
  final String? icon;
  final double width;
  final double? height;
  final Color fillColor;
  final Color labelColor;
  final AppButtonLoader loader;
  final String? loadingLabel;
  final Color? disabledFillColor;
  final Color? borderColor;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final spec = _ButtonSpec.of(context);

    return _ActionSurface(
      width: width,
      height: height ?? spec.height,
      radius: AppRadius.md,
      fillColor: fillColor,
      disabledFillColor: disabledFillColor ?? fillColor.withAlpha(128),
      borderColor: borderColor,
      borderWidth: borderWidth,
      foreground: labelColor,
      onSimplePressed: onSimplePressed,
      onAsyncPressed: onAsyncPressed,
      onValidate: onValidate,
      loader: loader,
      loadingLabel: loadingLabel,
      labelStyle: spec.label,
      spinnerSize: spec.spinnerSize,
      content: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Row(
          mainAxisSize: .min,
          children: [
            if (icon != null) ...[
              AppSvg.icon(icon!, size: spec.iconSize, color: labelColor),
              const SizedBox(width: AppSpacing.xs),
            ],
            Flexible(
              child: Text(
                label,
                style: spec.label.copyWith(color: labelColor),
                maxLines: 1,
                overflow: .ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Primary teal button — the main action on a screen.
///
/// Figma "Button / Style=Primary": h52, radius 14 (`radius/md`),
/// fill `brand/primary`, label Text/Button (16 SemiBold) `text/on-brand`.
/// Elder ("Button · Elder"): h64, label Text/Elder/Button (24 Bold).
/// Loading (Figma "Button loading"): same size, 20 px white ring spinner →
/// 10px gap → [loadingLabel] (e.g. "Saving…").
/// Used on: Continue / Next / Get started (Onboarding), Create account,
/// I took it now (Missed dose sheet), Reorder (Medicine detail),
/// Looks right, Save medicine, Done (Dose taken), Allow and continue.
class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    this.onSimplePressed,
    this.onAsyncPressed,
    this.onValidate,
    this.icon,
    this.width = double.infinity,
    this.height,
    this.loadingLabel,
    this.loader = AppButtonLoader.spinner,
  });

  final String label;

  /// Sync action (navigation, local state). Ignored while loading.
  final VoidCallback? onSimplePressed;

  /// Async action (API call). Button manages its own loading state.
  final Future<void> Function()? onAsyncPressed;

  /// Synchronous pre-check run before the loader starts. Return `false` to
  /// cancel the tap without calling [onAsyncPressed] — use for local checks
  /// (e.g. form validation) that shouldn't look like a network call.
  final bool Function()? onValidate;

  /// Optional SVG icon (from `AppAssets.icons`) shown before the label.
  final String? icon;
  final double width;

  /// Defaults to the mode's button height (52, or 64 in Elder).
  final double? height;

  /// Text next to the spinner while loading, e.g. "Saving…".
  final String? loadingLabel;

  /// Spinner (default) or dots ("Add to cart").
  final AppButtonLoader loader;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return _AppLabelButton(
      label: label,
      onSimplePressed: onSimplePressed,
      onAsyncPressed: onAsyncPressed,
      onValidate: onValidate,
      icon: icon,
      width: width,
      height: height,
      loader: loader,
      loadingLabel: loadingLabel,
      fillColor: c.primary,
      labelColor: c.onPrimary,
    );
  }
}

/// Soft teal button — the second action under a primary one.
///
/// Figma "Button / Style=Secondary": h52, radius 14,
/// fill `brand/primary-soft`, label `brand/primary`.
/// Used on: Not now (Permissions), Retake photo (Scan result),
/// Edit (Medicine detail), Call my pharmacist (Missed dose sheet).
class AppSecondaryButton extends StatelessWidget {
  const AppSecondaryButton({
    super.key,
    required this.label,
    this.onSimplePressed,
    this.onAsyncPressed,
    this.onValidate,
    this.icon,
    this.width = double.infinity,
    this.height,
    this.loadingLabel,
    this.loader = AppButtonLoader.spinner,
  });

  final String label;
  final VoidCallback? onSimplePressed;
  final Future<void> Function()? onAsyncPressed;
  final bool Function()? onValidate;
  final String? icon;
  final double width;
  final double? height;
  final String? loadingLabel;
  final AppButtonLoader loader;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return _AppLabelButton(
      label: label,
      onSimplePressed: onSimplePressed,
      onAsyncPressed: onAsyncPressed,
      onValidate: onValidate,
      icon: icon,
      width: width,
      height: height,
      loader: loader,
      loadingLabel: loadingLabel,
      fillColor: c.primarySoft,
      labelColor: c.primary,
    );
  }
}

/// Outline button (white fill, bordered).
///
/// Figma "Button / Style=Outline": h52, radius 14, fill `bg/card`,
/// border 1.5 `border/default`, label `text/primary`.
/// Elder: border 2 `brand/primary`, label `brand/primary`.
/// Used on: Skip, use offline (Account), Skip this dose (Missed dose sheet),
/// Google / Apple (Account).
///
/// Pass [color] for an outline on a coloured surface, e.g. "Snooze" on the
/// teal Next dose card or "Snooze 10 min" / "Skip" on Alarm
/// (`color: context.colors.onPrimary`): border + label take that colour
/// and the fill becomes transparent.
class AppOutlineButton extends StatelessWidget {
  const AppOutlineButton({
    super.key,
    required this.label,
    this.onSimplePressed,
    this.onAsyncPressed,
    this.onValidate,
    this.icon,
    this.color,
    this.width = double.infinity,
    this.height,
    this.loadingLabel,
    this.loader = AppButtonLoader.spinner,
  });

  final String label;
  final VoidCallback? onSimplePressed;
  final Future<void> Function()? onAsyncPressed;
  final bool Function()? onValidate;
  final String? icon;
  final Color? color;
  final double width;
  final double? height;
  final String? loadingLabel;
  final AppButtonLoader loader;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isElder = context.isElderMode;

    return _AppLabelButton(
      label: label,
      onSimplePressed: onSimplePressed,
      onAsyncPressed: onAsyncPressed,
      onValidate: onValidate,
      icon: icon,
      width: width,
      height: height,
      loader: loader,
      loadingLabel: loadingLabel,
      fillColor: color != null ? Colors.transparent : c.bgCard,
      disabledFillColor: color != null ? Colors.transparent : c.bgMuted,
      labelColor: color ?? (isElder ? c.primary : c.textPrimary),
      borderColor: color ?? (isElder ? c.primary : c.border),
      borderWidth: isElder ? 2 : 1.5,
    );
  }
}

/// Red button for destructive or urgent actions.
///
/// Figma "Button / Style=Danger": h52, radius 14, fill `status/missed`,
/// label `text/on-brand`.
/// Used on: Delete all my data (Privacy and backup), Emergency call.
class AppDangerButton extends StatelessWidget {
  const AppDangerButton({
    super.key,
    required this.label,
    this.onSimplePressed,
    this.onAsyncPressed,
    this.onValidate,
    this.icon,
    this.width = double.infinity,
    this.height,
    this.loadingLabel,
    this.loader = AppButtonLoader.spinner,
  });

  final String label;
  final VoidCallback? onSimplePressed;
  final Future<void> Function()? onAsyncPressed;
  final bool Function()? onValidate;
  final String? icon;
  final double width;
  final double? height;
  final String? loadingLabel;
  final AppButtonLoader loader;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return _AppLabelButton(
      label: label,
      onSimplePressed: onSimplePressed,
      onAsyncPressed: onAsyncPressed,
      onValidate: onValidate,
      icon: icon,
      width: width,
      height: height,
      loader: loader,
      loadingLabel: loadingLabel,
      fillColor: c.statusMissed,
      labelColor: c.onPrimary,
    );
  }
}

/// Square icon button. While [onAsyncPressed] runs, the icon is replaced by
/// a spinner of the same size (button size never changes).
///
/// Default: 44×44 (min tap target), radius 16, fill `bg/card`,
///   icon 22 `text/primary`.
///   Used on: the back button in every sub-screen header (Add · Schedule,
///   Medicine detail, Language, Reminders …), More "…" (Medicine detail).
/// [AppIconButton.filled]: 36×36, radius 10, fill `brand/primary`, white icon.
///   Used on: My medicines "+".
/// [AppIconButton.soft]: 44×44, radius 12, fill `brand/primary-soft`,
///   teal icon 22.
///   Used on: Home quick actions (Add, Scan, Records, Emergency).
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    this.onSimplePressed,
    this.onAsyncPressed,
    this.onValidate,
    this.size = AppSizes.minTap,
    this.iconSize = 22,
    this.radius = AppRadius.lg,
    this.backgroundColor,
    this.iconColor,
  }) : _variant = _IconButtonVariant.plain;

  const AppIconButton.filled({
    super.key,
    required this.icon,
    this.onSimplePressed,
    this.onAsyncPressed,
    this.onValidate,
    this.size = 36,
    this.iconSize = 20,
    this.radius = 10,
    this.backgroundColor,
    this.iconColor,
  }) : _variant = _IconButtonVariant.filled;

  const AppIconButton.soft({
    super.key,
    required this.icon,
    this.onSimplePressed,
    this.onAsyncPressed,
    this.onValidate,
    this.size = AppSizes.minTap,
    this.iconSize = 22,
    this.radius = 12,
    this.backgroundColor,
    this.iconColor,
  }) : _variant = _IconButtonVariant.soft;

  /// SVG asset path from `AppAssets.icons`.
  final String icon;
  final VoidCallback? onSimplePressed;
  final Future<void> Function()? onAsyncPressed;
  final bool Function()? onValidate;
  final double size;
  final double iconSize;
  final double radius;

  /// Override the variant's fill / icon colour.
  final Color? backgroundColor;
  final Color? iconColor;

  final _IconButtonVariant _variant;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (fill, tint) = switch (_variant) {
      _IconButtonVariant.plain => (c.bgCard, c.textPrimary),
      _IconButtonVariant.filled => (c.primary, c.onPrimary),
      _IconButtonVariant.soft => (c.primarySoft, c.primary),
    };
    final iconTint = iconColor ?? tint;

    return _ActionSurface(
      width: size,
      height: size,
      radius: radius,
      fillColor: backgroundColor ?? fill,
      foreground: iconTint,
      spinnerSize: iconSize,
      onSimplePressed: onSimplePressed,
      onAsyncPressed: onAsyncPressed,
      onValidate: onValidate,
      content: AppSvg.icon(icon, size: iconSize, color: iconTint),
    );
  }
}

enum _IconButtonVariant { plain, filled, soft }

/// Dashed outline "add" row.
///
/// Figma: full width, padding 12 vertical, radius 14, dashed 1.5 border
/// `brand/primary`, plus icon 18 → 8px gap → Text/Label `brand/primary`.
/// Used on: Add · Schedule ("Add another time").
class AppDashedButton extends StatelessWidget {
  const AppDashedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Defaults to `AppAssets.icons.plus` when null — pass a path to override.
  final String? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    const radius = BorderRadius.all(Radius.circular(AppRadius.md));

    return CustomPaint(
      painter: _DashedBorderPainter(color: c.primary, radius: AppRadius.md),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          splashColor: c.primary.withAlpha(38),
          highlightColor: c.primary.withAlpha(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              mainAxisAlignment: .center,
              children: [
                AppSvg.icon(
                  icon ?? AppAssets.icons.plus,
                  size: 18,
                  color: c.primary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Text(
                    label,
                    style: context.text.label.copyWith(color: c.primary),
                    maxLines: 1,
                    overflow: .ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  static const _strokeWidth = 1.5;
  static const _dash = 6.0;
  static const _gap = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = _strokeWidth
      ..style = PaintingStyle.stroke;
    final rect = Offset.zero & size;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          rect.deflate(_strokeWidth / 2),
          Radius.circular(radius),
        ),
      );

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + _dash), paint);
        distance += _dash + _gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) =>
      old.color != color || old.radius != radius;
}

/// Inline teal text link.
///
/// Figma: Text/Label (14 Medium) `brand/primary`, no background.
/// Used on: "See all" (Home · Today), "Skip" (Intro 1–3), "Cancel"
/// (upload progress).
class AppLinkButton extends StatelessWidget {
  const AppLinkButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Defaults to `brand/primary`. Intro "Skip" uses `text/secondary`.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        // Looks like plain text, but the tap area is at least 44 × 44.
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppSizes.minTap,
            minHeight: AppSizes.minTap,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
            child: Align(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                label,
                style: context.text.label.copyWith(
                  color: color ?? context.colors.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
