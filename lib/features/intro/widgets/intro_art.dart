import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/assets_const.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/app_svg.dart';
import '../../../core/utils/l10n.dart';
import '../models/intro_page.dart';

/// The animated picture inside the intro card. Figma "Onboarding intro ·
/// Animation (click Play)" (112:168).
///
/// The Figma frames give the story and the end state; the motion between
/// them is smoothed like a video: each element has its own time window
/// (they overlap), with ease-out entrances, a small spring on the cards, a
/// decaying wobble for the alarm, and gentle idle motion during the hold
/// (breathing 100 → 107 %, like the Assistant orb 74:125; ripple rings).
/// Each loop ends exactly on frame 1, so it repeats with no jump.
///
/// [animation] runs 0 → 1 over one loop ([IntroPage.artLoop]); the screen
/// repeats it while the page is on screen. With [still] (Reduce motion)
/// the picture shows the settled final frame and nothing moves.
///
/// Laid out on the 270 × 320 Figma canvas ([AppIntroArt]) and scaled to
/// fit the card. Text inside grows with the system text size up to
/// [AppIntroArt.maxTextScale] so the picture keeps its layout.
///
/// Intro 4 (Easy to read) is not in Figma yet; it follows the same
/// timing helpers and card style.
///
/// Used on: Intro 1–3 (29:211 / 29:246 / 29:281) and Intro 4, inside
/// `IntroHero`.
class IntroArt extends StatelessWidget {
  const IntroArt({
    super.key,
    required this.page,
    required this.animation,
    this.still = false,
  });

  final IntroPage page;
  final Animation<double> animation;

  /// Reduce motion: show the settled last frame, no movement.
  final bool still;

  @override
  Widget build(BuildContext context) {
    final loop = page.artLoop.inMicroseconds / Duration.microsecondsPerSecond;
    final time = _Time(
      still ? AlwaysStoppedAnimation(_stillAt(page) / loop) : animation,
      loop,
    );

    return RepaintBoundary(
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: AppIntroArt.maxTextScale,
        child: FittedBox(
          child: SizedBox(
            width: AppIntroArt.canvasWidth,
            height: AppIntroArt.canvasHeight,
            child: switch (page) {
              IntroPage.reminders => _RemindersArt(time, still: still),
              IntroPage.scan => _ScanArt(time),
              IntroPage.family => _FamilyArt(time),
              IntroPage.display => _DisplayArt(time, still: still),
            },
          ),
        ),
      ),
    );
  }

  /// The second of the loop that shows the settled last frame.
  static double _stillAt(IntroPage page) => switch (page) {
    IntroPage.reminders => _RemindersArt.settled,
    IntroPage.scan => _ScanArt.settled,
    IntroPage.family => _FamilyArt.settled,
    IntroPage.display => 0, // its still frame is a separate layout
  };
}

// ---------------------------------------------------------------------------
// Timeline helpers
// ---------------------------------------------------------------------------

/// The loop animation plus its length in seconds, so each element can be
/// written in seconds ("card springs up at 0.6–1.1 s").
class _Time {
  const _Time(this.animation, this.loop);

  final Animation<double> animation;
  final double loop;

  double get seconds => animation.value * loop;

  /// An animation derived from the loop: [f] gets the time in seconds.
  /// Feeds Fade / Scale / Rotation transitions, which repaint without
  /// rebuilding.
  Animation<double> at(double Function(double s) f) =>
      animation.drive(_At(loop, f));
}

class _At extends Animatable<double> {
  const _At(this.loop, this.f);

  final double loop;
  final double Function(double s) f;

  @override
  double transform(double t) => f(t * loop);
}

/// Progress 0 → 1 between seconds [a] and [b], shaped by [curve].
double _p(double s, double a, double b, [Curve curve = Curves.linear]) {
  if (s <= a) return 0;
  if (s >= b) return 1;
  return curve.transform((s - a) / (b - a));
}

double _lerp(double a, double b, double t) => a + (b - a) * t;

/// One smooth breath 0 → 1 → 0 between [a] and [b] (sine ease in-out).
double _breath(double s, double a, double b) {
  if (s <= a || s >= b) return 0;
  return (1 - math.cos(2 * math.pi * (s - a) / (b - a))) / 2;
}

/// A quick bump 0 → 1 → 0 between [a] and [b] (half sine).
double _bump(double s, double a, double b) {
  if (s <= a || s >= b) return 0;
  return math.sin(math.pi * (s - a) / (b - a));
}

/// The floating card's motion: springs up during [inA]–[inB], drops and
/// fades during [outA]–[outB].
class _CardMotion {
  const _CardMotion(this.inA, this.inB, this.outA, this.outB);

  final double inA;
  final double inB;
  final double outA;
  final double outB;

  double opacity(double s) =>
      _p(s, inA, inA + (inB - inA) * 0.6, Curves.easeOut) *
      (1 - _p(s, outA, outB, Curves.easeIn));

  double dy(double s) =>
      (1 - _p(s, inA, inB, Curves.easeOutBack)) *
          (AppIntroArt.chipHiddenTop - AppIntroArt.chipTop) +
      _p(s, outA, outB, Curves.easeInCubic) * AppIntroArt.chipExitDrop;
}

// ---------------------------------------------------------------------------
// Intro 1 · Never miss a dose (112:172 / 187 / 202 / 217), loop 4.2 s
// ---------------------------------------------------------------------------

/// The alarm wobbles and dies down, rings ripple out the whole time, the
/// reminder card springs up, the alarm breathes, the card slides away.
class _RemindersArt extends StatelessWidget {
  const _RemindersArt(this.time, {required this.still});

  final _Time time;
  final bool still;

  /// 0–0.8 s: about 6 swings from ±9° down to 0.
  static const _wobbleEnd = 0.8;
  static const _wobbleDegrees = 9.0;
  static const _wobbleTurns = 3.0;

  /// 0.9–4.1 s: one breath, 100 → 107 → 100 % (1.6 s each way).
  static const _breathA = 0.9;
  static const _breathB = 4.1;
  static const _breathScale = 0.07;

  /// Leaves 3.5–4.1 s, fully gone before the 4.2 s restart.
  static const _card = _CardMotion(0.6, 1.1, 3.5, 4.1);

  /// Settled last frame (Reduce motion): card up, alarm still.
  static const settled = 1.1;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    final alarm = RotationTransition(
      turns: time.at((s) {
        final p = _p(s, 0, _wobbleEnd);
        final swing = math.sin(2 * math.pi * _wobbleTurns * p);
        return _wobbleDegrees * swing * math.pow(1 - p, 1.5) / 360;
      }),
      child: ScaleTransition(
        scale: time.at(
          (s) => 1 + _breathScale * _breath(s, _breathA, _breathB),
        ),
        child: _Disc(
          size: AppIntroArt.alarm,
          icon: AppAssets.icons.clock,
          iconSize: AppIntroArt.alarmIcon,
        ),
      ),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _RipplePainter(time, color: c.primary, still: still),
          ),
        ),
        Positioned(
          left: AppIntroArt.alarmCentre.dx - AppIntroArt.alarm / 2,
          top: AppIntroArt.alarmCentre.dy - AppIntroArt.alarm / 2,
          child: alarm,
        ),
        _CardSlot(
          time: time,
          motion: _card,
          child: _ArtChip(
            icon: AppAssets.icons.bell,
            iconFill: c.primarySoft,
            iconColor: c.primary,
            label: context.l10n.introArtReminder,
          ),
        ),
      ],
    );
  }
}

/// Two rings rippling out of the alarm without a break: each grows
/// 110 → 230 and fades 50 % → 0 (ease out) over 1.4 s, one every 0.7 s.
/// 1.4 s divides the 4.2 s loop, so the ripples never jump at the restart.
/// Still: the Figma frame 4 ring (190, 15 %).
class _RipplePainter extends CustomPainter {
  _RipplePainter(this.time, {required this.color, required this.still})
    : super(repaint: time.animation);

  final _Time time;
  final Color color;
  final bool still;

  static const _life = 1.4;
  static const _rings = 2;
  static const _startOpacity = 0.5;
  static const _stillSize = 190.0;
  static const _stillOpacity = 0.15;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppIntroArt.ringStroke;

    void ring(double diameter, double opacity) {
      if (opacity <= 0) return;
      paint.color = color.withValues(alpha: color.a * opacity);
      canvas.drawCircle(
        AppIntroArt.alarmCentre,
        (diameter - AppIntroArt.ringStroke) / 2,
        paint,
      );
    }

    if (still) return ring(_stillSize, _stillOpacity);

    final s = time.seconds;
    for (var i = 0; i < _rings; i++) {
      final age = (s + i * _life / _rings) % _life / _life;
      ring(
        _lerp(
          AppIntroArt.alarm,
          AppIntroArt.ringEnd,
          Curves.easeOutCubic.transform(age),
        ),
        _startOpacity * (1 - age),
      );
    }
  }

  @override
  bool shouldRepaint(_RipplePainter old) =>
      old.color != color || old.still != still || old.time != time;
}

// ---------------------------------------------------------------------------
// Intro 2 · Scan the pack (112:238 / 254 / 270 / 286), loop 4.4 s
// ---------------------------------------------------------------------------

/// The scan line glides down and back with a soft trail while the dashes
/// travel round the frame; on "found" the frame turns solid green, the
/// pack pulses and the card springs up with a popping check.
class _ScanArt extends StatelessWidget {
  const _ScanArt(this.time);

  final _Time time;

  /// Found: 1.6–1.9 s in, 3.8–4.3 s back to scanning.
  static double found(double s) =>
      _p(s, 1.6, 1.9, Curves.easeOut) * (1 - _p(s, 3.8, 4.3, Curves.easeInOut));

  /// Pack: one pulse on found (1.6–2.0 s), a soft breath during the hold.
  static double _packScale(double s) =>
      1 + 0.04 * _bump(s, 1.6, 2.0) + 0.03 * _breath(s, 2.3, 3.8);

  static const _card = _CardMotion(1.8, 2.3, 3.8, 4.3);

  /// Settled last frame (Reduce motion): found, card up, check shown.
  static const settled = 2.3;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fromRect(
          rect: AppIntroArt.pack,
          child: ScaleTransition(
            scale: time.at(_packScale),
            child: const _Pack(),
          ),
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: _ScanPainter(
              time,
              scanning: c.primary,
              done: c.statusTaken,
            ),
          ),
        ),
        _CardSlot(
          time: time,
          motion: _card,
          child: _ArtChip(
            icon: AppAssets.icons.check,
            iconFill: c.statusTaken,
            iconColor: c.onPrimary,
            iconScale: time.at((s) => _p(s, 2.0, 2.3, Curves.easeOutBack)),
            label: context.l10n.introArtScanResult,
          ),
        ),
      ],
    );
  }
}

/// Scan frame + scan line, painted each tick (no rebuilds).
///
/// Frame: 3 pt stroke inside the 200 × 150 box. Dashed `brand/primary`
/// with the dashes travelling while scanning, cross-fading to solid
/// `status/taken` when found.
/// Line: fades in, glides down (0.1–0.9 s) and back up (0.9–1.6 s) with a
/// soft trail behind it, fades out as the pack is found.
class _ScanPainter extends CustomPainter {
  _ScanPainter(this.time, {required this.scanning, required this.done})
    : super(repaint: time.animation);

  final _Time time;
  final Color scanning;
  final Color done;

  static const _lineTop = 52.0;
  static const _lineBottom = 150.0;

  @override
  void paint(Canvas canvas, Size size) {
    final s = time.seconds;
    _paintFrame(canvas, s);
    _paintLine(canvas, s);
  }

  void _paintFrame(Canvas canvas, double s) {
    const stroke = AppIntroArt.scanStroke;
    final found = _ScanArt.found(s);
    final rrect = RRect.fromRectAndRadius(
      AppIntroArt.scanFrame.deflate(stroke / 2),
      const Radius.circular(AppIntroArt.scanFrameRadius - stroke / 2),
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    if (found < 1) {
      paint.color = scanning.withValues(alpha: scanning.a * (1 - found));
      const period = AppIntroArt.scanDash + AppIntroArt.scanGap;
      final shift = (s * AppIntroArt.scanDashSpeed) % period;
      final path = Path()..addRRect(rrect);
      for (final metric in path.computeMetrics()) {
        for (var d = shift - period; d < metric.length; d += period) {
          final a = math.max(d, 0.0);
          final b = math.min(d + AppIntroArt.scanDash, metric.length);
          if (b > a) canvas.drawPath(metric.extractPath(a, b), paint);
        }
      }
    }
    if (found > 0) {
      paint.color = done.withValues(alpha: done.a * found);
      canvas.drawRRect(rrect, paint);
    }
  }

  void _paintLine(Canvas canvas, double s) {
    final opacity =
        _p(s, 0, 0.2, Curves.easeOut) * (1 - _p(s, 1.5, 1.8, Curves.easeIn));
    if (opacity <= 0) return;

    final down = _p(s, 0.1, 0.9, Curves.easeInOutSine);
    final up = _p(s, 0.9, 1.6, Curves.easeInOutSine);
    final top = _lerp(_lineTop, _lineBottom, down - up);
    // The trail sits behind the line: above it going down, below going up.
    final goingUp = s > 0.9;

    const h = AppIntroArt.scanLineHeight;
    final line = Rect.fromLTWH(
      AppIntroArt.scanLineStart,
      top,
      AppIntroArt.scanLineWidth,
      h,
    );
    final trail = goingUp
        ? Rect.fromLTRB(
            line.left,
            line.bottom,
            line.right,
            line.bottom + AppIntroArt.scanGlow,
          )
        : Rect.fromLTRB(
            line.left,
            line.top - AppIntroArt.scanGlow,
            line.right,
            line.top,
          );
    final glow = scanning.withValues(alpha: 0.18 * opacity);
    canvas.drawRect(
      trail,
      Paint()
        ..shader = LinearGradient(
          begin: goingUp ? Alignment.topCenter : Alignment.bottomCenter,
          end: goingUp ? Alignment.bottomCenter : Alignment.topCenter,
          colors: [glow, glow.withValues(alpha: 0)],
        ).createShader(trail),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(line, const Radius.circular(h / 2)),
      Paint()..color = scanning.withValues(alpha: scanning.a * opacity),
    );
  }

  @override
  bool shouldRepaint(_ScanPainter old) =>
      old.time != time || old.scanning != scanning || old.done != done;
}

/// The medicine pack: white card, pill icon and two grey text lines.
class _Pack extends StatelessWidget {
  const _Pack();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final outlined = c.primarySoft == c.bgCard;

    Widget line(double top, double width) => PositionedDirectional(
      start: AppIntroArt.packInset,
      top: top,
      child: Container(
        width: width,
        height: AppIntroArt.packLineHeight,
        decoration: BoxDecoration(
          color: c.bgMuted,
          borderRadius: BorderRadius.circular(AppIntroArt.packLineHeight / 2),
        ),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: c.bgCard,
        borderRadius: BorderRadius.circular(AppIntroArt.packRadius),
        border: outlined ? Border.all(color: c.border) : null,
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            start: AppIntroArt.packInset,
            top: AppIntroArt.packInset,
            child: AppSvg.icon(
              AppAssets.icons.pill,
              size: AppIntroArt.packIcon,
              color: c.primary,
            ),
          ),
          line(AppIntroArt.packLineTop, AppIntroArt.packLineLong),
          line(
            AppIntroArt.packLineTop + AppIntroArt.packLineGap,
            AppIntroArt.packLineShort,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Intro 3 · Care that includes family (112:308 / 334 / 360 / 386), loop 4.4 s
// ---------------------------------------------------------------------------

/// The caregiver pops in, the line draws across, the heart pops and beats
/// twice, the card springs up; then everything retracts in reverse.
class _FamilyArt extends StatelessWidget {
  const _FamilyArt(this.time);

  final _Time time;

  static double _caregiverIn(double s) =>
      _p(s, 0, 0.5, Curves.easeOut) * (1 - _p(s, 4.1, 4.4, Curves.easeIn));

  static double _caregiverScale(double s) =>
      _lerp(0.85, 1, _p(s, 0, 0.5, Curves.easeOutBack)) -
      0.15 * _p(s, 4.1, 4.4, Curves.easeIn);

  static double _link(double s) =>
      _p(s, 0.4, 1.0, Curves.easeInOutCubic) *
      (1 - _p(s, 4.0, 4.3, Curves.easeInOutCubic));

  static double _heartIn(double s) =>
      _p(s, 1.0, 1.3, Curves.easeOutBack) *
      (1 - _p(s, 3.9, 4.1, Curves.easeIn));

  /// Two heartbeats during the hold.
  static double _heartScale(double s) =>
      _heartIn(s) * (1 + 0.18 * (_bump(s, 2.2, 2.55) + _bump(s, 3.0, 3.35)));

  static const _card = _CardMotion(1.3, 1.8, 3.7, 4.0);

  static const _linkMin = 2.0;
  static const _linkMax = AppIntroArt.caregiverStart - AppIntroArt.linkStart;

  /// Settled last frame (Reduce motion): everyone joined, card up.
  static const settled = 1.8;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    const labelOffset = (AppIntroArt.personLabelWidth - AppIntroArt.person) / 2;

    Widget place(double start, Widget child) => PositionedDirectional(
      start: start - labelOffset,
      top: AppIntroArt.personTop,
      width: AppIntroArt.personLabelWidth,
      child: child,
    );

    final link = Container(
      height: AppIntroArt.linkHeight,
      decoration: BoxDecoration(
        color: c.primary,
        borderRadius: BorderRadius.circular(AppIntroArt.linkHeight / 2),
      ),
    );

    final heart = Container(
      width: AppIntroArt.heartCircle,
      height: AppIntroArt.heartCircle,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
      child: AppSvg.icon(
        AppAssets.icons.heart,
        size: AppIntroArt.heartIcon,
        color: c.onPrimary,
      ),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        place(
          AppIntroArt.youStart,
          _Person(icon: AppAssets.icons.user, label: l10n.introArtYou),
        ),
        place(
          AppIntroArt.caregiverStart,
          FadeTransition(
            opacity: time.at(_caregiverIn),
            child: ScaleTransition(
              scale: time.at(_caregiverScale),
              alignment: AlignmentDirectional.topCenter.resolve(
                Directionality.of(context),
              ),
              child: _Person(
                icon: AppAssets.icons.users,
                label: l10n.introArtCaregiver,
              ),
            ),
          ),
        ),
        PositionedDirectional(
          start: AppIntroArt.linkStart,
          top: AppIntroArt.linkTop,
          child: AnimatedBuilder(
            animation: time.animation,
            builder: (context, child) => SizedBox(
              width: _lerp(_linkMin, _linkMax, _link(time.seconds)),
              child: child,
            ),
            child: link,
          ),
        ),
        PositionedDirectional(
          start: AppIntroArt.heart.dx,
          top: AppIntroArt.heart.dy,
          child: FadeTransition(
            opacity: time.at((s) => _heartIn(s).clamp(0.0, 1.0)),
            child: ScaleTransition(
              scale: time.at((s) => math.max(0, _heartScale(s))),
              child: heart,
            ),
          ),
        ),
        _CardSlot(
          time: time,
          motion: _card,
          child: _ArtChip(
            icon: AppAssets.icons.check,
            iconFill: c.statusTaken,
            iconColor: c.onPrimary,
            label: l10n.introArtFamilyDose,
          ),
        ),
      ],
    );
  }
}

/// A person: 76 white circle with a 34 icon, 13 pt caption 8 below.
class _Person extends StatelessWidget {
  const _Person({required this.icon, required this.label});

  final String icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Disc(
          size: AppIntroArt.person,
          icon: icon,
          iconSize: AppIntroArt.personIcon,
        ),
        const SizedBox(height: AppIntroArt.personLabelGap),
        Text(
          label,
          style: context.text.caption.copyWith(
            color: context.colors.textSecondary,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Intro 4 · Easy to read, your way (not in Figma yet), loop 6 s
// ---------------------------------------------------------------------------

/// A sample reminder screen shows the three looks in turn: Standard →
/// Elder (bigger text, 64 pt button) → High contrast (black borders,
/// stronger colours) → back to Standard, so the loop is seamless. The
/// chip above names the look (glyph + word, never colour alone) and gives
/// a small pulse on each change.
///
/// Only this picture is drawn in the other palettes ([AppPalette.lerp]);
/// the app's own theme never changes here. Choosing a look belongs to the
/// future theme settings.
///
/// Reduce motion: the three looks stacked, each named beside it.
class _DisplayArt extends StatelessWidget {
  const _DisplayArt(this.time, {required this.still});

  final _Time time;
  final bool still;

  /// Elder look: in 1.4–2.0 s, out 3.4–4.0 s (as High contrast comes in).
  static double elder(double s) =>
      _p(s, 1.4, 2.0, Curves.easeInOutCubic) *
      (1 - _p(s, 3.4, 4.0, Curves.easeInOutCubic));

  /// High contrast look: in 3.4–4.0 s, out 5.4–6.0 s (back to Standard).
  static double contrast(double s) =>
      _p(s, 3.4, 4.0, Curves.easeInOutCubic) *
      (1 - _p(s, 5.4, 6.0, Curves.easeInOutCubic));

  static double standard(double s) =>
      (1 - elder(s) - contrast(s)).clamp(0.0, 1.0);

  /// A chip label shows only in the second half of its look's blend: the
  /// old name fades out before the new one fades in (no overlapping words).
  static double _labelIn(double weight) => ((weight - 0.5) * 2).clamp(0.0, 1.0);

  /// The chip pulses 100 → 106 % on each change.
  static double _chipScale(double s) =>
      1 + 0.06 * (_bump(s, 1.4, 2.0) + _bump(s, 3.4, 4.0) + _bump(s, 5.4, 6.0));

  @override
  Widget build(BuildContext context) {
    if (still) return const _DisplayStill();

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: AppIntroArt.displayChipTop,
          child: Center(
            child: ScaleTransition(
              scale: time.at(_chipScale),
              child: _ModeChip(
                standard: time.at((s) => _labelIn(standard(s))),
                elder: time.at((s) => _labelIn(elder(s))),
                contrast: time.at((s) => _labelIn(contrast(s))),
              ),
            ),
          ),
        ),
        Positioned(
          left: AppIntroArt.displayScreenSide,
          right: AppIntroArt.displayScreenSide,
          top: AppIntroArt.displayScreenTop,
          child: AnimatedBuilder(
            animation: time.animation,
            builder: (context, _) {
              final s = time.seconds;
              return FittedBox(
                fit: BoxFit.fitWidth,
                child: _SampleScreen(elder: elder(s), contrast: contrast(s)),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Floating card like [_ArtChip] naming the look on screen. The three
/// labels cross-fade; the chip keeps the widest one's size so it doesn't
/// jump.
class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.standard,
    required this.elder,
    required this.contrast,
  });

  /// Opacity of each look's name (0 → 1).
  final Animation<double> standard;
  final Animation<double> elder;
  final Animation<double> contrast;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final outlined = c.primarySoft == c.bgCard;

    return Container(
      constraints: const BoxConstraints(maxWidth: AppIntroArt.chipMaxWidth),
      padding: const EdgeInsets.symmetric(
        horizontal: AppIntroArt.chipPadH,
        vertical: AppIntroArt.chipPadV,
      ),
      decoration: BoxDecoration(
        color: c.bgCard,
        borderRadius: BorderRadius.circular(AppIntroArt.chipRadius),
        boxShadow: AppShadows.raised,
        border: outlined ? Border.all(color: c.border) : null,
      ),
      child: Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [
          FadeTransition(
            opacity: standard,
            child: const _ModeLabel(AppThemeMode.standard),
          ),
          FadeTransition(
            opacity: elder,
            child: const _ModeLabel(AppThemeMode.elder),
          ),
          FadeTransition(
            opacity: contrast,
            child: const _ModeLabel(AppThemeMode.highContrast),
          ),
        ],
      ),
    );
  }
}

/// Glyph circle + the look's name.
class _ModeLabel extends StatelessWidget {
  const _ModeLabel(this.mode);

  final AppThemeMode mode;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppIntroArt.chipIconCircle,
          height: AppIntroArt.chipIconCircle,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.primarySoft,
            shape: BoxShape.circle,
          ),
          child: _ModeGlyph(mode, color: c.primary),
        ),
        const SizedBox(width: AppIntroArt.chipGap),
        Flexible(
          child: Text(
            _modeName(context, mode),
            style: context.text.label.copyWith(color: c.textPrimary),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

String _modeName(BuildContext context, AppThemeMode mode) {
  final l10n = context.l10n;
  return switch (mode) {
    AppThemeMode.standard => l10n.introArtModeStandard,
    AppThemeMode.elder => l10n.introArtModeElder,
    AppThemeMode.highContrast => l10n.introArtModeContrast,
  };
}

/// The look's symbol: a small "Aa" (Standard), a large bold "Aa" (Elder),
/// a half-filled circle (High contrast). Decorative: the word next to it
/// carries the meaning, so it is hidden from screen readers.
class _ModeGlyph extends StatelessWidget {
  const _ModeGlyph(this.mode, {required this.color});

  final AppThemeMode mode;
  final Color color;

  /// Typographic sample, the same in every language (like iOS's text-size
  /// icon); not user-facing copy.
  static const _sample = 'Aa';

  @override
  Widget build(BuildContext context) {
    final glyph = switch (mode) {
      AppThemeMode.highContrast => CustomPaint(
        size: const Size.square(AppIntroArt.displayGlyph),
        painter: _ContrastGlyphPainter(color),
      ),
      _ => FittedBox(
        child: Text(
          _sample,
          textScaler: TextScaler.noScaling,
          style:
              (mode == AppThemeMode.elder
                      ? context.text.heading
                      : context.text.overline)
                  .copyWith(color: color, height: 1),
        ),
      ),
    };
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: AppIntroArt.displayGlyph,
        child: Center(child: glyph),
      ),
    );
  }
}

/// A ring with its start half filled (the common contrast symbol).
class _ContrastGlyphPainter extends CustomPainter {
  const _ContrastGlyphPainter(this.color);

  final Color color;

  static const _stroke = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final radius = (size.shortestSide - _stroke) / 2;
    final paint = Paint()..color = color;
    canvas
      ..drawCircle(
        centre,
        radius,
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = _stroke,
      )
      ..drawArc(
        Rect.fromCircle(center: centre, radius: radius),
        math.pi / 2,
        math.pi,
        true,
        paint..style = PaintingStyle.fill,
      );
  }

  @override
  bool shouldRepaint(_ContrastGlyphPainter old) => old.color != color;
}

/// A sample "Today" screen at real phone size: one reminder card with a
/// "Mark as taken" button, drawn in a mix of the three looks.
/// [elder] / [contrast] (0 → 1) blend the palette, text and sizes from
/// Standard. Decorative (it is not a real button), so hidden from screen
/// readers; the chip says which look is shown.
class _SampleScreen extends StatelessWidget {
  const _SampleScreen({required this.elder, required this.contrast});

  final double elder;
  final double contrast;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.text;
    final p = AppPalette.standard
        .lerp(AppPalette.elder, elder)
        .lerp(AppPalette.highContrast, contrast);
    final disc = _lerp(
      AppIntroArt.displayDisc,
      AppIntroArt.displayDiscElder,
      elder,
    );
    final border = BorderSide(
      color: p.border,
      width: _lerp(
        AppIntroArt.displayBorder,
        AppIntroArt.displayBorderContrast,
        contrast,
      ),
    );

    final card = Container(
      padding: const EdgeInsets.all(AppIntroArt.displaySamplePad),
      decoration: BoxDecoration(
        color: p.bgCard,
        borderRadius: AppRadius.cardRadius,
        border: Border.fromBorderSide(border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: disc,
                height: disc,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: p.primarySoft,
                  shape: BoxShape.circle,
                  border: p.primarySoft == p.bgCard
                      ? Border.fromBorderSide(border)
                      : null,
                ),
                child: AppSvg.icon(
                  AppAssets.icons.pill,
                  size: _lerp(
                    AppIntroArt.displayDiscIcon,
                    AppIntroArt.displayDiscIconElder,
                    elder,
                  ),
                  color: p.primary,
                ),
              ),
              const SizedBox(width: AppIntroArt.displayGap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.introArtScanResult,
                      style: TextStyle.lerp(
                        t.bodyStrong,
                        t.elderStrong,
                        elder,
                      )!.copyWith(color: p.textPrimary),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      l10n.introArtDose,
                      style: TextStyle.lerp(
                        t.caption,
                        t.elderLabel,
                        elder,
                      )!.copyWith(color: p.textSecondary),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppIntroArt.displaySamplePad),
          Container(
            height: _lerp(
              AppSizes.buttonHeight,
              AppSizes.buttonHeightElder,
              elder,
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(
              horizontal: AppIntroArt.displayGap,
            ),
            decoration: BoxDecoration(
              color: p.primary,
              borderRadius: AppRadius.cardRadius,
            ),
            child: Text(
              l10n.introArtMarkTaken,
              style: TextStyle.lerp(
                t.button,
                t.elderButton,
                elder,
              )!.copyWith(color: p.onPrimary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );

    return ExcludeSemantics(
      child: Container(
        width: AppIntroArt.displaySampleWidth,
        padding: const EdgeInsets.all(AppIntroArt.displaySamplePad),
        decoration: BoxDecoration(
          color: p.bgApp,
          borderRadius: BorderRadius.circular(AppIntroArt.displaySampleRadius),
          border: Border.fromBorderSide(border),
          boxShadow: AppShadows.raised,
        ),
        child: card,
      ),
    );
  }
}

/// Reduce motion: the three looks stacked, each named beside it.
class _DisplayStill extends StatelessWidget {
  const _DisplayStill();

  @override
  Widget build(BuildContext context) {
    Widget look(AppThemeMode mode) => Row(
      children: [
        SizedBox(
          width: AppIntroArt.displayStillWidth,
          child: FittedBox(
            fit: BoxFit.fitWidth,
            child: _SampleScreen(
              elder: mode == AppThemeMode.elder ? 1 : 0,
              contrast: mode == AppThemeMode.highContrast ? 1 : 0,
            ),
          ),
        ),
        const SizedBox(width: AppIntroArt.displayStillGap),
        Expanded(
          child: Text(
            _modeName(context, mode),
            style: context.text.label.copyWith(
              color: context.colors.textPrimary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, mode) in AppThemeMode.values.indexed) ...[
            if (i > 0) const SizedBox(height: AppIntroArt.displayStillGap),
            look(mode),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared pieces
// ---------------------------------------------------------------------------

/// White circle with a `brand/primary` icon (alarm, people). Gets the
/// black border in High contrast, where the card behind is white too.
class _Disc extends StatelessWidget {
  const _Disc({required this.size, required this.icon, required this.iconSize});

  final double size;
  final String icon;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final outlined = c.primarySoft == c.bgCard;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.bgCard,
        shape: BoxShape.circle,
        border: outlined ? Border.all(color: c.border) : null,
      ),
      child: AppSvg.icon(icon, size: iconSize, color: c.primary),
    );
  }
}

/// Places the floating card centred at [AppIntroArt.chipTop] and moves it
/// with [motion] (spring up, drop and fade away).
class _CardSlot extends StatelessWidget {
  const _CardSlot({
    required this.time,
    required this.motion,
    required this.child,
  });

  final _Time time;
  final _CardMotion motion;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      top: AppIntroArt.chipTop,
      child: FadeTransition(
        opacity: time.at(motion.opacity),
        child: AnimatedBuilder(
          animation: time.animation,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, motion.dy(time.seconds)),
            child: child,
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

/// Floating card: white, radius 16, `Elevation/Raised`, 32 icon circle +
/// Text/Label. Always icon + words (status colour never alone).
class _ArtChip extends StatelessWidget {
  const _ArtChip({
    required this.icon,
    required this.iconFill,
    required this.iconColor,
    required this.label,
    this.iconScale = kAlwaysCompleteAnimation,
  });

  final String icon;
  final Color iconFill;
  final Color iconColor;
  final String label;

  /// Lets the icon pop in after the card (Intro 2's check).
  final Animation<double> iconScale;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final outlined = c.primarySoft == c.bgCard;

    return Container(
      constraints: const BoxConstraints(maxWidth: AppIntroArt.chipMaxWidth),
      padding: const EdgeInsets.symmetric(
        horizontal: AppIntroArt.chipPadH,
        vertical: AppIntroArt.chipPadV,
      ),
      decoration: BoxDecoration(
        color: c.bgCard,
        borderRadius: BorderRadius.circular(AppIntroArt.chipRadius),
        boxShadow: AppShadows.raised,
        border: outlined ? Border.all(color: c.border) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ScaleTransition(
            scale: iconScale,
            child: Container(
              width: AppIntroArt.chipIconCircle,
              height: AppIntroArt.chipIconCircle,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: iconFill,
                shape: BoxShape.circle,
              ),
              child: AppSvg.icon(
                icon,
                size: AppIntroArt.chipIcon,
                color: iconColor,
              ),
            ),
          ),
          const SizedBox(width: AppIntroArt.chipGap),
          Flexible(
            child: Text(
              label,
              style: context.text.label.copyWith(color: c.textPrimary),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
