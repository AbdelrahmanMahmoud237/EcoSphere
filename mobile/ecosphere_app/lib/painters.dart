import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'theme.dart';

/// Circular ring progress indicator
class RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color bgColor;
  final double strokeWidth;

  RingPainter({
    required this.progress,
    required this.color,
    required this.bgColor,
    this.strokeWidth = 8,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Background arc
    paint.color = bgColor;
    canvas.drawCircle(center, radius, paint);

    // Progress arc
    paint.shader = SweepGradient(
      startAngle: -math.pi / 2,
      endAngle: -math.pi / 2 + 2 * math.pi * progress,
      colors: [color, color.withOpacity(0.6)],
    ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(RingPainter old) => old.progress != progress;
}

/// Full speedometer arc with tick marks
class SpeedometerPainter extends CustomPainter {
  final double speed;
  final double maxSpeed;
  final Color activeColor;

  SpeedometerPainter({
    required this.speed,
    required this.maxSpeed,
    required this.activeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.44;
    const startAngle = math.pi * 0.75;
    const sweepAngle = math.pi * 1.5;

    final bgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..color = kBorder;

    // Track background
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius),
        startAngle, sweepAngle, false, bgPaint);

    // Active portion
    final progress = (speed / maxSpeed).clamp(0.0, 1.0);
    if (progress > 0) {
      final activePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: startAngle,
          endAngle: startAngle + sweepAngle * progress,
          colors: [activeColor.withOpacity(0.6), activeColor],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius),
          startAngle, sweepAngle * progress, false, activePaint);
    }

    // Tick marks
    final tickPaint = Paint()
      ..color = kMuted.withOpacity(0.4)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i <= 30; i++) {
      final angle = startAngle + (sweepAngle * i / 30);
      final isMajor = i % 5 == 0;
      final inner = radius - (isMajor ? 22 : 14);
      final outer = radius - 4;
      canvas.drawLine(
        Offset(center.dx + inner * math.cos(angle), center.dy + inner * math.sin(angle)),
        Offset(center.dx + outer * math.cos(angle), center.dy + outer * math.sin(angle)),
        tickPaint..strokeWidth = isMajor ? 2 : 1,
      );
    }

    // Needle dot
    final dotPaint = Paint()..color = activeColor..style = PaintingStyle.fill;
    canvas.drawCircle(center, 6, dotPaint);
    canvas.drawCircle(center, 4, Paint()..color = kBg);
  }

  @override
  bool shouldRepaint(SpeedometerPainter old) =>
      old.speed != speed || old.activeColor != activeColor;
}
