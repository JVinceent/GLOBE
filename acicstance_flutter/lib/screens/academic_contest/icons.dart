/// Ports the subset of `SS_ICON` (INDEX.HTML ~line 2307-2347) actually used
/// by `acsItems` plus the promo callout's megaphone, via acicstance-app's
/// `app/screens/academicContest/icons.tsx` — scoped to this screen the same
/// incremental way every other icon set in this migration has been.
library;

import 'package:flutter/material.dart';

Paint _stroke(Color color, double width, double scale) => Paint()
  ..color = color
  ..strokeWidth = width * scale
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// Looks up a support item's icon by key — ports `ssSvg(key)` (~line 2349
/// of INDEX.HTML).
Widget supportIcon(String key, Color color, {double size = 22}) {
  switch (key) {
    case 'ticket':
      return CustomPaint(size: Size(size, size), painter: _TicketPainter(color));
    case 'bus':
      return CustomPaint(size: Size(size, size), painter: _BusPainter(color));
    case 'printer':
      return CustomPaint(size: Size(size, size), painter: _PrinterPainter(color));
    case 'mug':
      return CustomPaint(size: Size(size, size), painter: _MugPainter(color));
    case 'shirt':
      return CustomPaint(size: Size(size, size), painter: _ShirtPainter(color));
    case 'megaphone':
      return MegaphoneIcon(color: color, size: size);
    default:
      return SizedBox(width: size, height: size);
  }
}

class _TicketPainter extends CustomPainter {
  _TicketPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(3 * scale, 6 * scale, 18 * scale, 12 * scale), Radius.circular(2 * scale)),
      paint,
    );
    // Dashed vertical divider — Canvas has no built-in dash, so draw short segments.
    final dashPaint = _stroke(color, 1.8, scale);
    var y = 6.0;
    while (y < 18) {
      canvas.drawLine(Offset(9 * scale, y * scale), Offset(9 * scale, (y + 2) * scale), dashPaint);
      y += 3;
    }
  }

  @override
  bool shouldRepaint(covariant _TicketPainter oldDelegate) => oldDelegate.color != color;
}

class _BusPainter extends CustomPainter {
  _BusPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(3 * scale, 7 * scale, 18 * scale, 9 * scale), Radius.circular(2 * scale)),
      paint,
    );
    canvas.drawLine(Offset(3 * scale, 12 * scale), Offset(21 * scale, 12 * scale), paint);
    canvas.drawCircle(Offset(7.5 * scale, 17.5 * scale), 1.5 * scale, paint);
    canvas.drawCircle(Offset(16.5 * scale, 17.5 * scale), 1.5 * scale, paint);
  }

  @override
  bool shouldRepaint(covariant _BusPainter oldDelegate) => oldDelegate.color != color;
}

class _PrinterPainter extends CustomPainter {
  _PrinterPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final path = Path()
      ..moveTo(6 * scale, 9 * scale)
      ..lineTo(6 * scale, 2 * scale)
      ..lineTo(18 * scale, 2 * scale)
      ..lineTo(18 * scale, 9 * scale);
    canvas.drawPath(path, paint);
    final body = Path()
      ..moveTo(6 * scale, 18 * scale)
      ..lineTo(4 * scale, 18 * scale)
      ..cubicTo(2.9 * scale, 18 * scale, 2 * scale, 17.1 * scale, 2 * scale, 16 * scale)
      ..lineTo(2 * scale, 11 * scale)
      ..cubicTo(2 * scale, 9.9 * scale, 2.9 * scale, 9 * scale, 4 * scale, 9 * scale)
      ..lineTo(20 * scale, 9 * scale)
      ..cubicTo(21.1 * scale, 9 * scale, 22 * scale, 9.9 * scale, 22 * scale, 11 * scale)
      ..lineTo(22 * scale, 16 * scale)
      ..cubicTo(22 * scale, 17.1 * scale, 21.1 * scale, 18 * scale, 20 * scale, 18 * scale)
      ..lineTo(18 * scale, 18 * scale);
    canvas.drawPath(body, paint);
    canvas.drawRect(Rect.fromLTWH(6 * scale, 14 * scale, 12 * scale, 8 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant _PrinterPainter oldDelegate) => oldDelegate.color != color;
}

class _MugPainter extends CustomPainter {
  _MugPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final path = Path()
      ..moveTo(4 * scale, 3 * scale)
      ..lineTo(20 * scale, 3 * scale)
      ..lineTo(18.5 * scale, 15 * scale)
      ..cubicTo(18.3 * scale, 16.7 * scale, 16.9 * scale, 17.5 * scale, 15.5 * scale, 17.5 * scale)
      ..lineTo(8.5 * scale, 17.5 * scale)
      ..cubicTo(7.1 * scale, 17.5 * scale, 5.7 * scale, 16.7 * scale, 5.5 * scale, 15 * scale)
      ..close();
    canvas.drawPath(path, paint);
    canvas.drawLine(Offset(8 * scale, 21 * scale), Offset(16 * scale, 21 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant _MugPainter oldDelegate) => oldDelegate.color != color;
}

class _ShirtPainter extends CustomPainter {
  _ShirtPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final path = Path()
      ..moveTo(8 * scale, 3 * scale)
      ..lineTo(12 * scale, 5 * scale)
      ..lineTo(16 * scale, 3 * scale)
      ..lineTo(20 * scale, 7 * scale)
      ..lineTo(17 * scale, 10 * scale)
      ..lineTo(17 * scale, 21 * scale)
      ..lineTo(7 * scale, 21 * scale)
      ..lineTo(7 * scale, 10 * scale)
      ..lineTo(4 * scale, 7 * scale)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ShirtPainter oldDelegate) => oldDelegate.color != color;
}

class MegaphoneIcon extends StatelessWidget {
  const MegaphoneIcon({super.key, required this.color, this.size = 18});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _MegaphonePainter(color));
}

class _MegaphonePainter extends CustomPainter {
  _MegaphonePainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final path = Path()
      ..moveTo(3 * scale, 10 * scale)
      ..lineTo(3 * scale, 13 * scale)
      ..cubicTo(3 * scale, 13.55 * scale, 3.45 * scale, 14 * scale, 4 * scale, 14 * scale)
      ..lineTo(5 * scale, 14 * scale)
      ..lineTo(10 * scale, 18 * scale)
      ..lineTo(10 * scale, 5 * scale)
      ..lineTo(5 * scale, 9 * scale)
      ..lineTo(4 * scale, 9 * scale)
      ..cubicTo(3.45 * scale, 9 * scale, 3 * scale, 9.45 * scale, 3 * scale, 10 * scale)
      ..close();
    canvas.drawPath(path, paint);
    final ring1 = Path()
      ..moveTo(14 * scale, 8 * scale)
      ..arcToPoint(Offset(14 * scale, 14 * scale), radius: Radius.circular(3.5 * scale));
    canvas.drawPath(ring1, paint);
    final ring2 = Path()
      ..moveTo(17 * scale, 5.5 * scale)
      ..arcToPoint(Offset(17 * scale, 16.5 * scale), radius: Radius.circular(7 * scale));
    canvas.drawPath(ring2, paint);
  }

  @override
  bool shouldRepaint(covariant _MegaphonePainter oldDelegate) => oldDelegate.color != color;
}
