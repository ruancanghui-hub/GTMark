import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/qing_theme.dart';
import '../../l10n/app_localizations.dart';
import 'character_motion.dart';

/// Water-drop hero driven by [CharacterMotionPhase].
///
/// CustomPaint today; Rive/Lottie can swap the painter while keeping the same
/// progress + phase inputs.
class QwCharacterFill extends StatefulWidget {
  const QwCharacterFill({
    super.key,
    required this.progress,
    required this.percent,
    this.name,
  });

  final double progress;
  final int percent;
  final String? name;

  @override
  State<QwCharacterFill> createState() => _QwCharacterFillState();
}

class _QwCharacterFillState extends State<QwCharacterFill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wave;
  CharacterMotionClock _clock = const CharacterMotionClock();
  late double _lastProgress;
  double _fillBegin = 0;
  late double _fillEnd;
  int _fillGen = 0;
  Timer? _phaseTimer;

  @override
  void initState() {
    super.initState();
    _lastProgress = widget.progress.clamp(0.0, 1.0);
    _fillEnd = _lastProgress;
    _wave = AnimationController(
      vsync: this,
      duration: CharacterMotionConfig.wavePeriod,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncWaveTicker();
  }

  @override
  void didUpdateWidget(covariant QwCharacterFill oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.progress.clamp(0.0, 1.0);
    if ((next - _lastProgress).abs() > CharacterMotionConfig.progressEpsilon) {
      final now = DateTime.now();
      _clock = _clock.onProgressChanged(
        previous: _lastProgress,
        next: next,
        now: now,
      );
      _fillBegin = _fillEnd;
      _fillEnd = next;
      _fillGen += 1;
      _lastProgress = next;
      _schedulePhaseExpiry();
    }
    _syncWaveTicker();
  }

  @override
  void dispose() {
    _phaseTimer?.cancel();
    _wave.dispose();
    super.dispose();
  }

  bool get _reduceMotion {
    return MediaQuery.disableAnimationsOf(context);
  }

  CharacterMotionPhase get _phase {
    return resolveCharacterMotionPhase(
      progress: widget.progress,
      now: DateTime.now(),
      clock: _clock,
      reduceMotion: _reduceMotion,
    );
  }

  void _syncWaveTicker() {
    // Finite windows only — avoid endless tickers so widget tests can settle.
    final phase = resolveCharacterMotionPhase(
      progress: widget.progress,
      now: DateTime.now(),
      clock: _clock,
      reduceMotion: _reduceMotion,
    );
    final shouldRun = !_reduceMotion &&
        (phase == CharacterMotionPhase.sipping ||
            phase == CharacterMotionPhase.celebrating);
    if (shouldRun) {
      if (!_wave.isAnimating) {
        _wave.repeat();
      }
    } else if (_wave.isAnimating) {
      _wave.stop();
      _wave.value = 0;
    }
  }

  void _schedulePhaseExpiry() {
    _phaseTimer?.cancel();
    final deadline = _clock.nextDeadline;
    if (deadline == null) return;
    final wait = deadline.difference(DateTime.now());
    if (wait.isNegative) {
      if (mounted) setState(() {});
      return;
    }
    _phaseTimer = Timer(wait + const Duration(milliseconds: 16), () {
      if (!mounted) return;
      setState(() {});
      _syncWaveTicker();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = widget.name ?? l10n.heroCharacterName;
    final phase = _phase;
    final amplitude = waveAmplitudeFor(phase, reduceMotion: _reduceMotion);
    final bounce = bounceScaleFor(phase);
    final fillDuration = _reduceMotion
        ? Duration.zero
        : CharacterMotionConfig.fillTween;

    return Semantics(
      label: '$label ${widget.percent}%',
      child: TweenAnimationBuilder<double>(
        key: ValueKey(_fillGen),
        tween: Tween(begin: _fillBegin, end: _fillEnd),
        duration: fillDuration,
        curve: Curves.easeOutCubic,
        builder: (context, fill, _) {
          return AnimatedScale(
            scale: bounce,
            duration: _reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 280),
            curve: Curves.easeOutBack,
            child: SizedBox(
              key: const ValueKey('home-character-fill'),
              height: 280,
              child: Column(
                children: [
                  Expanded(
                    child: AnimatedBuilder(
                      animation: _wave,
                      builder: (context, _) {
                        return CustomPaint(
                          painter: _DropCharacterPainter(
                            fill: fill,
                            wavePhase: _wave.value * math.pi * 2,
                            waveAmplitude: amplitude,
                            celebrating:
                                phase == CharacterMotionPhase.celebrating,
                          ),
                          child: const SizedBox.expand(),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    '${widget.percent}%',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DropCharacterPainter extends CustomPainter {
  const _DropCharacterPainter({
    required this.fill,
    required this.wavePhase,
    required this.waveAmplitude,
    required this.celebrating,
  });

  final double fill;
  final double wavePhase;
  final double waveAmplitude;
  final bool celebrating;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.52);
    final scale = math.min(size.width, size.height) / 220;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);

    final dropPath = Path()
      ..moveTo(0, -88)
      ..cubicTo(42, -40, 70, 10, 70, 48)
      ..cubicTo(70, 92, 38, 118, 0, 118)
      ..cubicTo(-38, 118, -70, 92, -70, 48)
      ..cubicTo(-70, 10, -42, -40, 0, -88)
      ..close();

    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = celebrating ? 5 : 4
      ..color = Colors.white.withValues(alpha: celebrating ? 1 : 0.92);
    final body = Paint()
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.35),
          QwColors.aqua.withValues(alpha: 0.25),
        ],
      ).createShader(const Rect.fromLTWH(-80, -100, 160, 230));

    canvas.drawPath(dropPath, body);

    canvas.save();
    canvas.clipPath(dropPath);
    final fillTop = 118 - (118 + 88) * fill;
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          QwColors.aqua.withValues(alpha: 0.75),
          QwColors.primary,
          QwColors.primaryDeep,
        ],
      ).createShader(Rect.fromLTRB(-80, fillTop, 80, 120));
    canvas.drawRect(Rect.fromLTRB(-80, fillTop, 80, 120), fillPaint);

    if (waveAmplitude > 0 && fill > 0) {
      final wave = Path()..moveTo(-70, fillTop);
      for (var x = -70.0; x <= 70; x += 4) {
        final y =
            fillTop + math.sin((x / 14) + wavePhase + fill * 2) * waveAmplitude;
        wave.lineTo(x, y);
      }
      canvas.drawPath(
        wave,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white.withValues(alpha: 0.55),
      );
    }
    canvas.restore();

    canvas.drawPath(dropPath, outline);

    // Eyes — blink-ish squash when celebrating.
    final eyePaint = Paint()..color = QwColors.ink.withValues(alpha: 0.82);
    final eyeRy = celebrating ? 4.5 : 7.0;
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-22, 18), width: 14, height: eyeRy * 2),
      eyePaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(22, 18), width: 14, height: eyeRy * 2),
      eyePaint,
    );
    final shine = Paint()..color = Colors.white;
    canvas.drawCircle(const Offset(-20, 15), 2.2, shine);
    canvas.drawCircle(const Offset(24, 15), 2.2, shine);

    // Smile widens on celebrate.
    final smileLift = celebrating ? 58.0 : 54.0;
    final smile = Path()
      ..moveTo(-16, 42)
      ..quadraticBezierTo(0, smileLift, 16, 42);
    canvas.drawPath(
      smile,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = celebrating ? 3.8 : 3.2
        ..strokeCap = StrokeCap.round
        ..color = QwColors.ink.withValues(alpha: 0.75),
    );

    if (celebrating) {
      final spark = Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round;
      for (final tip in const [
        Offset(-52, -70),
        Offset(58, -62),
        Offset(-48, 70),
        Offset(50, 78),
      ]) {
        canvas.drawLine(tip, tip + const Offset(6, -6), spark);
        canvas.drawLine(tip, tip + const Offset(-6, -6), spark);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DropCharacterPainter oldDelegate) {
    return oldDelegate.fill != fill ||
        oldDelegate.wavePhase != wavePhase ||
        oldDelegate.waveAmplitude != waveAmplitude ||
        oldDelegate.celebrating != celebrating;
  }
}
