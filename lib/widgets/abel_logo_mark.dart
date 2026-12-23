import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

/// Vector rendering of the Abel Techsoft geometric mark (cyan bar + lime chevron).
class AbelLogoMark extends StatelessWidget {
  const AbelLogoMark({
    super.key,
    this.size = 48,
    this.barColor = AppTheme.brandCyan,
    this.legsColor = AppTheme.brandLime,
  });

  final double size;
  final Color barColor;
  final Color legsColor;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _AbelLogoPainter(barColor: barColor, legsColor: legsColor),
    );
  }
}

class _AbelLogoPainter extends CustomPainter {
  const _AbelLogoPainter({
    required this.barColor,
    required this.legsColor,
  });

  final Color barColor;
  final Color legsColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Top horizontal cyan bar
    final barPaint = Paint()..color = barColor;
    final barRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.08, h * 0.10, w * 0.84, h * 0.18),
      Radius.circular(w * 0.03),
    );
    canvas.drawRRect(barRect, barPaint);

    // Lower lime chevron ("A" legs)
    final legsPaint = Paint()
      ..color = legsColor
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(w * 0.44, h * 0.35)
      ..lineTo(w * 0.56, h * 0.35)
      ..lineTo(w * 0.92, h * 0.90)
      ..lineTo(w * 0.72, h * 0.90)
      ..lineTo(w * 0.50, h * 0.55)
      ..lineTo(w * 0.28, h * 0.90)
      ..lineTo(w * 0.08, h * 0.90)
      ..close();

    canvas.drawPath(path, legsPaint);
  }

  @override
  bool shouldRepaint(covariant _AbelLogoPainter oldDelegate) =>
      oldDelegate.barColor != barColor || oldDelegate.legsColor != legsColor;
}

