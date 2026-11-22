import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';

/// Voice of the assistant. Each one has its own orb colour.
enum AssistantVoice { female, male }

/// What the orb is doing (Figma "Assistant orb · Animation").
enum AssistantOrbState {
  /// No motion. Lists, cards, settings rows.
  still,

  /// Waiting for the user: orb scales 100% ↔ 107%, 1.6 s each way,
  /// ease in-out. Bars stay still.
  idle,

  /// Microphone open and the user is speaking: bars rise and fall like a
  /// voice wave (4 steps × 300 ms, ease in-out, 1.2 s loop) while a soft
  /// ring grows from the orb (96 → 134 px) and fades out (50% → 0).
  listening,
}

/// The voice assistant's orb, drawn in code so the bars can move and it
/// stays sharp at any size.
///
/// Figma "Assistant orb" (Voice=Female teal / Voice=Male indigo) and
/// "Assistant orb · Animation": 96 px orb with a gradient fill, a soft
/// highlight, a thin inner ring and 5 white bars.
/// Used on: Choose assistant (onboarding), Voice assistant (settings),
/// Home + Today floating voice button, Alarm ("Read this aloud"),
/// Assistant sheet (idle while waiting, listening while the mic is open).
///
/// The listening ring paints OUTSIDE the orb's box (up to 134/96 ≈ 1.4×
/// the size), so the layout never jumps — just leave some room around it
/// and don't put it inside a parent that clips.
class AppAssistantOrb extends StatefulWidget {
  const AppAssistantOrb({
    super.key,
    this.voice = AssistantVoice.female,
    this.state = AssistantOrbState.still,
    this.size = 64,
    this.onTap,
  });

  final AssistantVoice voice;
  final AssistantOrbState state;

  /// Orb diameter. Figma 96; 64 on Choose assistant / Voice assistant,
  /// 40 for the floating voice button, 24 next to "Read this aloud".
  final double size;

  /// e.g. open the Assistant sheet or play a voice preview.
  final VoidCallback? onTap;

  @override
  State<AppAssistantOrb> createState() => _AppAssistantOrbState();
}

class _AppAssistantOrbState extends State<AppAssistantOrb>
    with TickerProviderStateMixin {
  static const _waveLoop = Duration(milliseconds: 1200); // 4 × 300 ms
  static const _breathHalf = Duration(milliseconds: 1600);

  late final AnimationController _wave = AnimationController(
    vsync: this,
    duration: _waveLoop,
  );
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: _breathHalf,
  );
  late final Animation<double> _scale = Tween(
    begin: 1.0,
    end: 1.07,
  ).animate(CurvedAnimation(parent: _breath, curve: Curves.easeInOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(AppAssistantOrb old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) _sync();
  }

  /// Start / stop the controllers for the current state.
  void _sync() {
    final reduce = context.reduceMotion;
    final listening = widget.state == AssistantOrbState.listening && !reduce;
    final idle = widget.state == AssistantOrbState.idle && !reduce;

    if (listening) {
      if (!_wave.isAnimating) _wave.repeat();
    } else {
      _wave
        ..stop()
        ..value = 0;
    }

    if (idle) {
      if (!_breath.isAnimating) _breath.repeat(reverse: true);
    } else {
      _breath
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _wave.dispose();
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final female = widget.voice == AssistantVoice.female;
    final c = context.colors;

    final orb = AnimatedBuilder(
      animation: Listenable.merge([_wave, _breath]),
      builder: (context, _) {
        final listening = _wave.isAnimating;
        return Transform.scale(
          scale: _scale.value,
          child: CustomPaint(
            size: Size.square(widget.size),
            painter: _OrbPainter(
              female: female,
              ringColor: female ? c.primary : c.statusInfo,
              wave: listening ? _wave.value : null,
            ),
          ),
        );
      },
    );

    final semantic = Semantics(
      label: switch (widget.state) {
        AssistantOrbState.listening => 'Voice assistant, listening',
        _ => 'Voice assistant',
      },
      button: widget.onTap != null,
      child: orb,
    );

    if (widget.onTap == null) return semantic;

    return GestureDetector(
      behavior: .opaque,
      onTap: widget.onTap,
      child: semantic,
    );
  }
}

/// Paints the Figma orb in a 96-unit space, scaled to the widget size.
class _OrbPainter extends CustomPainter {
  _OrbPainter({
    required this.female,
    required this.ringColor,
    required this.wave,
  });

  final bool female;
  final Color ringColor;

  /// 0 → 1 through the 1.2 s listening loop, or null when not listening.
  final double? wave;

  // Gradients from the Figma components.
  static const _femaleColors = [Color(0xFF12B5A0), Color(0xFF0A6B87)];
  static const _maleColors = [Color(0xFF4F6BED), Color(0xFF2B3A9E)];

  /// Bar heights for the 4 listening frames (Figma frames 1–4). Frame 1 is
  /// also the still / idle pose.
  static const _frames = [
    [14.0, 26.0, 38.0, 22.0, 12.0],
    [26.0, 38.0, 16.0, 34.0, 22.0],
    [34.0, 16.0, 30.0, 12.0, 32.0],
    [18.0, 32.0, 24.0, 38.0, 16.0],
  ];
  static const _barX = [27.0, 37.5, 48.0, 58.5, 69.0];
  static const _barWidth = 6.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 96);
    const center = Offset(48, 48);

    // Listening ring: r 46.5 → 65.5 (96 → 134 px incl. stroke),
    // opacity 50% → 0. Like the Figma frames it grows over frames 1–4
    // (900 ms) and is invisible for the last step before it restarts.
    if (wave != null) {
      final p = (wave! * 4 / 3).clamp(0.0, 1.0);
      canvas.drawCircle(
        center,
        46.5 + (65.5 - 46.5) * p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = ringColor.withValues(alpha: 0.5 * (1 - p)),
      );
    }

    // Orb body: linear gradient between the exact Figma points
    // (top-left light → bottom-right dark).
    canvas.drawCircle(
      center,
      48,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(-8.64, 11.52),
          const Offset(68.16, 69.12),
          female ? _femaleColors : _maleColors,
        ),
    );

    // Soft highlight, then the thin inner ring.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(45, 31), width: 70, height: 50),
      Paint()..color = Colors.white.withValues(alpha: 0.16),
    );
    canvas.drawCircle(
      center,
      37.25,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white.withValues(alpha: 0.35),
    );

    // Bars, centred on the orb's middle line.
    final heights = _barHeights();
    final barPaint = Paint()..color = Colors.white;
    for (var i = 0; i < 5; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(_barX[i] + _barWidth / 2, 48),
            width: _barWidth,
            height: heights[i],
          ),
          const Radius.circular(_barWidth / 2),
        ),
        barPaint,
      );
    }

    canvas.restore();
  }

  /// Ease in-out between the 4 frames, 300 ms each.
  List<double> _barHeights() {
    if (wave == null) return _frames.first;
    final t = wave! * _frames.length;
    final from = t.floor() % _frames.length;
    final to = (from + 1) % _frames.length;
    final k = Curves.easeInOut.transform(t - t.floor());
    return [
      for (var i = 0; i < 5; i++)
        _frames[from][i] + (_frames[to][i] - _frames[from][i]) * k,
    ];
  }

  @override
  bool shouldRepaint(_OrbPainter old) =>
      old.wave != wave || old.female != female || old.ringColor != ringColor;
}
