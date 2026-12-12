import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/qing_theme.dart';
import '../../l10n/app_localizations.dart';

/// Water-drop hero character filled by daily progress (P0 custom paint;
/// P1 may swap to Rive/Lottie state machine).
class QwCharacterFill extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final clipped = progress.clamp(0.0, 1.0);
    final label = name ?? l10n.heroCharacterName;

    return Semantics(
      label: '$label $percent%',
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: clipped),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) {
          return SizedBox(
            key: const ValueKey('home-character-fill'),
            height: 280,
            child: Column(
              children: [
                Expanded(
                  child: CustomPaint(
                    painter: _DropCharacterPainter(fill: value),
                    child: const SizedBox.expand(),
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
                  '$percent%',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DropCharacterPainter extends CustomPainter {
  const _DropCharacterPainter({required this.fill});

  final double fill;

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
      ..strokeWidth = 4
      ..color = Colors.white.withValues(alpha: 0.92);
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

    // Soft wave line on fill surface.
    final wave = Path()..moveTo(-70, fillTop);
    for (var x = -70.0; x <= 70; x += 4) {
      final y = fillTop + math.sin((x + fill * 40) / 14) * 3.5;
      wave.lineTo(x, y);
    }
    canvas.drawPath(
      wave,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.55),
    );
    canvas.restore();

    canvas.drawPath(dropPath, outline);

    // Eyes
    final eyePaint = Paint()..color = QwColors.ink.withValues(alpha: 0.82);
    canvas.drawCircle(const Offset(-22, 18), 7, eyePaint);
    canvas.drawCircle(const Offset(22, 18), 7, eyePaint);
    final shine = Paint()..color = Colors.white;
    canvas.drawCircle(const Offset(-20, 15), 2.2, shine);
    canvas.drawCircle(const Offset(24, 15), 2.2, shine);

    // Smile
    final smile = Path()
      ..moveTo(-16, 42)
      ..quadraticBezierTo(0, 54, 16, 42);
    canvas.drawPath(
      smile,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round
        ..color = QwColors.ink.withValues(alpha: 0.75),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DropCharacterPainter oldDelegate) {
    return oldDelegate.fill != fill;
  }
}
