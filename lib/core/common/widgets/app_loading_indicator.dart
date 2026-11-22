import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../constants/assets_const.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/app_svg.dart';
import 'app_buttons.dart';
import 'app_list_widgets.dart';

/// Figma "Loading · Animation" → TIMING SPEC FOR DEVELOPERS.
///
/// - Spinner: 1000 ms per turn, linear, clockwise, repeat. Stop on a whole
///   turn, then fade out.
/// - Skeleton: 1200 ms cycle, opacity 100 → 60 → 100, ease in-out.
/// - Progress bar: follows real progress, ease out. Never loop a fake bar.
/// - Dots: 900 ms loop, 3 steps of 300 ms.
/// - Delay before showing any loader: 300 ms. Minimum time shown: 500 ms
///   (avoids flicker).
/// - Reduce motion on: no rotation, no pulse. Show text and a still bar.
/// - Elder mode: same timing, bigger spinner (28 / 44 px) and a text label.
class AppLoadingTiming {
  AppLoadingTiming._();

  static const turn = Duration(milliseconds: 1000);
  static const pulseHalf = Duration(milliseconds: 600);
  static const dotStep = Duration(milliseconds: 300);
  static const showDelay = Duration(milliseconds: 300);
  static const minShown = Duration(milliseconds: 500);

  /// Easing to the next whole turn when the work finishes.
  static const stopOnTurn = Duration(milliseconds: 260);
  static const fade = Duration(milliseconds: 150);
}

// =============================================================================
// 1 · SPINNER
// =============================================================================

/// Ring spinner: a full `border/default` track with a 3/4 `brand/primary`
/// arc, one clockwise turn per second.
///
/// Figma "Spinner rotation": 56 px demo, ring stroke 5. In buttons: 20 px,
/// stroke 3, white (28 px in Elder).
///
/// Pass [turns] to drive the rotation from outside (buttons do this so they
/// can stop on a whole turn). Otherwise it spins by itself, and stays still
/// when Reduce motion is on.
class AppSpinner extends StatefulWidget {
  const AppSpinner({
    super.key,
    this.size = 28,
    this.color,
    this.trackColor,
    this.turns,
  });

  final double size;

  /// Arc colour. Defaults to `brand/primary`.
  final Color? color;

  /// Ring colour. Defaults to `border/default`.
  final Color? trackColor;

  /// 0 → 1 = one turn. Leave null to let the spinner animate itself.
  final Animation<double>? turns;

  @override
  State<AppSpinner> createState() => _AppSpinnerState();
}

class _AppSpinnerState extends State<AppSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppLoadingTiming.turn,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.turns == null && !context.reduceMotion) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final turns = widget.turns ?? _controller;

    return Semantics(
      label: 'Loading',
      child: RotationTransition(
        turns: turns,
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _RingPainter(
            arc: widget.color ?? c.primary,
            track: widget.trackColor ?? c.border,
            // Figma: 56 → 5, 20 → 3.
            stroke: math.max(3, widget.size * 0.09),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.arc,
    required this.track,
    required this.stroke,
  });

  final Color arc;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    canvas.drawOval(rect, paint..color = track);
    // 3/4 arc, starting at 12 o'clock, clockwise (Figma "Arc").
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 1.5,
      false,
      paint..color = arc,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.arc != arc || old.track != track || old.stroke != stroke;
}

/// Page / section loader: spinner, plus a text label in Elder mode or
/// when Reduce motion is on.
///
/// Size: 28 (Standard) / 44 (Elder).
/// Used on: State · Loading, `AppScaffold(isLoading: true)`.
class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({super.key, this.size, this.color, this.label});

  /// Defaults to 28, or 44 in Elder mode.
  final double? size;
  final Color? color;

  /// Always shown when given. Otherwise "Loading…" is shown only in Elder
  /// mode or with Reduce motion on.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final elder = context.isElderMode;
    final text = label ?? (elder || context.reduceMotion ? 'Loading…' : null);

    return Column(
      mainAxisSize: .min,
      children: [
        AppSpinner(size: size ?? (elder ? 44 : 28), color: color),
        if (text != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            text,
            textAlign: .center,
            style: (elder ? AppTextStyles.elderLabel : AppTextStyles.label)
                .copyWith(color: c.textPrimary),
          ),
        ],
      ],
    );
  }
}

// =============================================================================
// 2 · DELAY + MINIMUM TIME (no flicker)
// =============================================================================

/// Shows [child] only if [visible] stays true for 300 ms, and keeps it for
/// at least 500 ms once shown, then fades it out.
///
/// Wrap any loader whose "loading" flag comes from real work, so quick
/// responses never flash a spinner. AppScaffold's `isLoading` overlay
/// already uses it.
class AppDelayedVisibility extends StatefulWidget {
  const AppDelayedVisibility({
    super.key,
    required this.visible,
    required this.child,
  });

  final bool visible;
  final Widget child;

  @override
  State<AppDelayedVisibility> createState() => _AppDelayedVisibilityState();
}

/// Owns the timer + notifier lifecycle only. No setState.
class _AppDelayedVisibilityState extends State<AppDelayedVisibility> {
  Timer? _timer;
  final ValueNotifier<bool> _shown = ValueNotifier(false);
  DateTime? _shownAt;

  @override
  void initState() {
    super.initState();
    if (widget.visible) _scheduleShow();
  }

  @override
  void didUpdateWidget(AppDelayedVisibility old) {
    super.didUpdateWidget(old);
    if (widget.visible == old.visible) return;
    widget.visible ? _scheduleShow() : _scheduleHide();
  }

  void _scheduleShow() {
    _timer?.cancel();
    if (_shown.value) return;
    _timer = Timer(AppLoadingTiming.showDelay, () {
      if (!mounted) return;
      _shownAt = DateTime.now();
      _shown.value = true;
    });
  }

  void _scheduleHide() {
    _timer?.cancel();
    if (!_shown.value) return;
    final elapsed = DateTime.now().difference(_shownAt!);
    final remaining = AppLoadingTiming.minShown - elapsed;
    _timer = Timer(remaining.isNegative ? Duration.zero : remaining, () {
      if (mounted) _shown.value = false;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _shown,
      builder: (context, shown, _) => AnimatedSwitcher(
        duration: AppLoadingTiming.fade,
        child: shown ? widget.child : const SizedBox.shrink(),
      ),
    );
  }
}

// =============================================================================
// 3 · SKELETON
// =============================================================================

/// Pulses everything inside it: opacity 100% → 60% → 100%, 600 ms each way,
/// ease in-out. Still (100%) when Reduce motion is on.
///
/// Wrap a whole placeholder layout in ONE [AppSkeleton] so all bars pulse
/// together:
/// ```dart
/// AppSkeleton(child: Column(children: [
///   AppSkeletonTile(), SizedBox(height: 12), AppSkeletonTile(),
/// ]))
/// ```
/// Used on: State · Loading, first load of Today, Medicines, Records,
/// Orders, Store home.
class AppSkeleton extends StatefulWidget {
  const AppSkeleton({super.key, required this.child});

  final Widget child;

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppLoadingTiming.pulseHalf,
  );
  late final Animation<double> _opacity = Tween(
    begin: 1.0,
    end: 0.6,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: ExcludeSemantics(
        child: FadeTransition(opacity: _opacity, child: widget.child),
      ),
    );
  }
}

/// One grey placeholder bar / block.
///
/// Figma: fill `bg/muted`, radius 8. Bars 16 / 14 / 12 / 10 tall,
/// icon block 48×48.
class AppSkeletonBox extends StatelessWidget {
  const AppSkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = AppRadius.sm,
  });

  /// Null = fill the available width.
  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.colors.bgMuted,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Placeholder card matching the Figma skeleton frames.
///
/// Figma "Skeleton pulse": card fill `bg/card`, border 1 `border/default`,
/// radius 16, padding 16.
///   Default (Card 2): 48 icon block → 12px gap → bars 14 + 10 (gap 8).
///   [AppSkeletonTile.text] (Card 1): bars 16 + 12 (gap 10).
/// Put it inside an [AppSkeleton] to make it pulse.
class AppSkeletonTile extends StatelessWidget {
  const AppSkeletonTile({super.key}) : _withIcon = true;

  const AppSkeletonTile.text({super.key}) : _withIcon = false;

  final bool _withIcon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    final lines = LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        return Column(
          mainAxisSize: .min,
          crossAxisAlignment: .start,
          children: _withIcon
              ? [
                  AppSkeletonBox(width: w * 0.85, height: 14),
                  const SizedBox(height: AppSpacing.xs),
                  AppSkeletonBox(width: w * 0.5, height: 10),
                ]
              : [
                  AppSkeletonBox(width: w * 0.8, height: 16),
                  const SizedBox(height: 10),
                  AppSkeletonBox(width: w * 0.5, height: 12),
                ],
        );
      },
    );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: c.bgCard,
        border: Border.all(color: c.border),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: _withIcon
          ? Row(
              children: [
                const AppSkeletonBox(width: 48, height: 48),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: lines),
              ],
            )
          : lines,
    );
  }
}

// =============================================================================
// 4 · PROGRESS BAR
// =============================================================================

/// Determinate progress bar. Follows REAL progress (never loop a fake bar),
/// easing out to each new value.
///
/// Figma "Progress bar": track 8 tall, radius 4, `bg/muted`;
/// fill `brand/primary`.
/// Figma "Splash loading": track 6 tall, white @ 25 %, fill white, 700 ms.
///
/// Used on: Prescription upload, Add record (photo), Back up to my account
/// (via AppUploadProgress), Splash.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.value,
    this.color,
    this.trackColor,
    this.height = 8,
    this.duration = const Duration(milliseconds: 300),
  });

  /// 0.0 – 1.0.
  final double value;

  /// Fill colour. Defaults to `brand/primary`.
  final Color? color;

  /// Track colour. Defaults to `bg/muted`.
  final Color? trackColor;

  /// Bar height; the radius is half of it.
  final double height;

  /// Ease-out time to each new value (zero with Reduce motion).
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final target = value.clamp(0.0, 1.0);
    final radius = BorderRadius.circular(height / 2);

    return Semantics(
      value: '${(target * 100).round()}%',
      child: ClipRRect(
        borderRadius: radius,
        child: SizedBox(
          height: height,
          child: ColoredBox(
            color: trackColor ?? c.bgMuted,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: target),
              duration: context.reduceMotion ? Duration.zero : duration,
              curve: Curves.easeOut,
              builder: (context, v, _) => FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: v,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color ?? c.primary,
                    borderRadius: radius,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Upload card: title, real progress, percent and Cancel.
///
/// Figma "Progress bar" frames: icon/file 24 `brand/primary` → 12px gap →
/// Text/Body strong title; 26px → bar; 16px → percent Text/Label
/// `text/primary` + "Cancel" Text/Label `brand/primary`.
/// When [offline] is true the bar stops and the text becomes
/// "Saved on this phone" (Figma note).
/// Used on: Prescription upload, Add record (photo), Back up to my account.
class AppUploadProgress extends StatelessWidget {
  const AppUploadProgress({
    super.key,
    required this.title,
    required this.progress,
    this.onCancel,
    this.offline = false,
    this.icon,
    this.cancelLabel = 'Cancel',
    this.offlineLabel = 'Saved on this phone',
  });

  final String title;

  /// 0.0 – 1.0, from the real upload.
  final double progress;
  final VoidCallback? onCancel;
  final bool offline;

  /// Defaults to `AppAssets.icons.file`.
  final String? icon;
  final String cancelLabel;
  final String offlineLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        children: [
          Row(
            children: [
              AppSvg.icon(icon ?? AppAssets.icons.file, color: c.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.bodyStrong.copyWith(
                    color: c.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: .ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),
          AppProgressBar(
            value: progress,
            color: offline ? c.textSecondary : null,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  offline ? offlineLabel : '${(progress * 100).round()}%',
                  style: AppTextStyles.label.copyWith(color: c.textPrimary),
                ),
              ),
              if (onCancel != null && !offline)
                AppLinkButton(label: cancelLabel, onPressed: onCancel),
            ],
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// 5 · INLINE DOTS
// =============================================================================

/// Three dots that take turns at 100% / 30% opacity, 300 ms each
/// (0.9 s loop). For small actions such as "Add to cart".
///
/// Figma "Inline dots": dots 10, 8px gap, white on the primary button.
/// Used inside buttons via `loader: AppButtonLoader.dots`, or on its own.
class AppLoadingDots extends StatefulWidget {
  const AppLoadingDots({super.key, this.color, this.size = 10});

  /// Defaults to `brand/primary`.
  final Color? color;
  final double size;

  @override
  State<AppLoadingDots> createState() => _AppLoadingDotsState();
}

class _AppLoadingDotsState extends State<AppLoadingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppLoadingTiming.dotStep * 3,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? context.colors.primary;

    return Semantics(
      label: 'Loading',
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          // Reduce motion: hold the middle dot.
          final active = context.reduceMotion
              ? 1
              : (_controller.value * 3).floor().clamp(0, 2);
          return Row(
            mainAxisSize: .min,
            children: [
              for (var i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.xs),
                Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: i == active ? 1 : 0.3),
                    shape: .circle,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
