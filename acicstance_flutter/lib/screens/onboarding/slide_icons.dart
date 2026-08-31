import 'package:flutter/material.dart';

/// Ports the three `.ob-slide` icons (~line 1037/1044/1051 of INDEX.HTML) —
/// always white, since they sit on a colored gradient tile regardless of
/// theme, via acicstance-app's `app/screens/Onboarding.tsx` `SLIDE_ICONS`
/// map. Drawn with [CustomPainter] rather than pulling in a full SVG
/// dependency for three simple 24x24 glyphs.
Widget slideIcon(String id, {double size = 44}) {
  switch (id) {
    case 'queue':
      return CustomPaint(size: Size(size, size), painter: _QueuePainter());
    case 'services':
      return CustomPaint(size: Size(size, size), painter: _ServicesPainter());
    case 'points':
      return CustomPaint(size: Size(size, size), painter: _PointsPainter());
    default:
      return SizedBox(width: size, height: size);
  }
}

Paint _strokePaint() => Paint()
  ..color = Colors.white
  ..strokeWidth = 2
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// A clock face — ports `<Circle cx=12 cy=12 r=9 /><Path d="M12 7v5l3.5 2"/>`.
class _QueuePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _strokePaint()..strokeWidth = 2 * scale;
    final center = Offset(12 * scale, 12 * scale);
    canvas.drawCircle(center, 9 * scale, paint);
    final path = Path()
      ..moveTo(12 * scale, 7 * scale)
      ..lineTo(12 * scale, 12 * scale)
      ..lineTo(15.5 * scale, 14 * scale);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A 2x2 grid of rounded squares — ports the four `<Rect>` app-tile icon.
class _ServicesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _strokePaint()..strokeWidth = 2 * scale;
    final radius = Radius.circular(1.5 * scale);
    for (final origin in const [Offset(3, 3), Offset(14, 3), Offset(3, 14), Offset(14, 14)]) {
      final rect = Rect.fromLTWH(origin.dx * scale, origin.dy * scale, 7 * scale, 7 * scale);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, radius), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A coin stacked on a ledger — ports the points/rewards icon (a "$"-like
/// coin shape above a rectangle ledger with a vertical divider line).
class _PointsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _strokePaint()..strokeWidth = 2 * scale;

    final coin = Path()
      ..moveTo(12 * scale, 8 * scale)
      ..cubicTo(10 * scale, 8 * scale, 8.5 * scale, 7 * scale, 8.5 * scale, 5.5 * scale)
      ..cubicTo(8.5 * scale, 4.5 * scale, 9.5 * scale, 3 * scale, 11 * scale, 3.5 * scale)
      ..cubicTo(12 * scale, 3.85 * scale, 12 * scale, 6 * scale, 12 * scale, 8 * scale)
      ..moveTo(12 * scale, 8 * scale)
      ..cubicTo(14 * scale, 8 * scale, 15.5 * scale, 7 * scale, 15.5 * scale, 5.5 * scale)
      ..cubicTo(15.5 * scale, 4.5 * scale, 13.5 * scale, 3 * scale, 12 * scale, 3.5 * scale)
      ..cubicTo(12 * scale, 3.85 * scale, 12 * scale, 6 * scale, 12 * scale, 8 * scale);
    canvas.drawPath(coin, paint);

    final ledger = Rect.fromLTWH(3 * scale, 8 * scale, 18 * scale, 13 * scale);
    canvas.drawRRect(RRect.fromRectAndRadius(ledger, Radius.circular(1 * scale)), paint);

    canvas.drawLine(Offset(12 * scale, 8 * scale), Offset(12 * scale, 21 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
