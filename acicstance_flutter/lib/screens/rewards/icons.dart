import 'package:flutter/material.dart';

/// Ports the gift/redeem icon reused by `#redeemPointsBtn`'s "View More"
/// button (~line 1182 of INDEX.HTML, `stroke="white"` — it sits on the
/// brand-blue gradient button), via acicstance-app's `app/screens/
/// rewards/icons.tsx`. `color` defaults to white to keep the Rewards
/// callsite unchanged; Profile (Phase 7) will pass its own for the promo
/// variant sitting on a neutral surface.
class GiftIcon extends StatelessWidget {
  const GiftIcon({super.key, this.size = 16, this.color = Colors.white});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _GiftPainter(color));
}

class _GiftPainter extends CustomPainter {
  _GiftPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2 * scale
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final box = Rect.fromLTWH(3 * scale, 8 * scale, 18 * scale, 13 * scale);
    canvas.drawRRect(RRect.fromRectAndRadius(box, Radius.circular(1 * scale)), paint);
    canvas.drawLine(Offset(12 * scale, 8 * scale), Offset(12 * scale, 21 * scale), paint);
    canvas.drawLine(Offset(3 * scale, 12 * scale), Offset(21 * scale, 12 * scale), paint);

    final bow = Path()
      ..moveTo(12 * scale, 8 * scale)
      ..cubicTo(10 * scale, 8 * scale, 8.5 * scale, 7 * scale, 8.5 * scale, 5.5 * scale)
      ..cubicTo(8.5 * scale, 4 * scale, 9.5 * scale, 3.5 * scale, 11 * scale, 3.5 * scale)
      ..cubicTo(12 * scale, 3.5 * scale, 12 * scale, 6 * scale, 12 * scale, 8 * scale)
      ..moveTo(12 * scale, 8 * scale)
      ..cubicTo(14 * scale, 8 * scale, 15.5 * scale, 7 * scale, 15.5 * scale, 5.5 * scale)
      ..cubicTo(15.5 * scale, 4 * scale, 14.5 * scale, 3.5 * scale, 13 * scale, 3.5 * scale)
      ..cubicTo(12 * scale, 3.5 * scale, 12 * scale, 6 * scale, 12 * scale, 8 * scale);
    canvas.drawPath(bow, paint);
  }

  @override
  bool shouldRepaint(covariant _GiftPainter old) => old.color != color;
}
