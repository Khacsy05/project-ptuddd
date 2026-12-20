import 'package:flutter/material.dart';

/// Vẽ mặt sân cỏ bóng đá 2D (sọc cỏ tối, đường biên, vòng cấm, vòng tròn giữa sân).
class PitchPainter extends CustomPainter {
  const PitchPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const stripeA = Color(0xFF0C2419);
    const stripeB = Color(0xFF113122);
    const stripeCount = 8;
    final stripeHeight = size.height / stripeCount;

    for (int i = 0; i < stripeCount; i++) {
      final paint = Paint()..color = i.isEven ? stripeA : stripeB;
      canvas.drawRect(
        Rect.fromLTWH(0, i * stripeHeight, size.width, stripeHeight + 0.5),
        paint,
      );
    }

    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    const margin = 10.0;
    final pitchRect = Rect.fromLTWH(
      margin,
      margin,
      (size.width - margin * 2).clamp(1.0, size.width),
      (size.height - margin * 2).clamp(1.0, size.height),
    );
    canvas.drawRect(pitchRect, linePaint);

    // Đường giữa sân & vòng tròn trung tâm
    final midY = pitchRect.top + pitchRect.height / 2;
    canvas.drawLine(
      Offset(pitchRect.left, midY),
      Offset(pitchRect.right, midY),
      linePaint,
    );
    final center = Offset(pitchRect.left + pitchRect.width / 2, midY);
    final circleRadius = pitchRect.width * 0.14;
    canvas.drawCircle(center, circleRadius, linePaint);

    final spotPaint = Paint()..color = Colors.white.withValues(alpha: 0.55);
    canvas.drawCircle(center, 2.5, spotPaint);

    // Khu vực 16m50 & 5m50 hai đầu sân
    final boxW = pitchRect.width * 0.56;
    final boxH = pitchRect.height * 0.16;
    final goalW = pitchRect.width * 0.28;
    final goalH = pitchRect.height * 0.06;
    final boxLeft = pitchRect.left + (pitchRect.width - boxW) / 2;
    final goalLeft = pitchRect.left + (pitchRect.width - goalW) / 2;

    canvas.drawRect(
      Rect.fromLTWH(boxLeft, pitchRect.top, boxW, boxH),
      linePaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(goalLeft, pitchRect.top, goalW, goalH),
      linePaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(boxLeft, pitchRect.bottom - boxH, boxW, boxH),
      linePaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(goalLeft, pitchRect.bottom - goalH, goalW, goalH),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
