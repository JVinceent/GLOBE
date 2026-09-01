/// Ports the subset of `SS_ICON` (INDEX.HTML ~line 2307-2347) actually used
/// by Phase 12's `ssGrantingItems`/`ssBorrowingItems` fixtures — 15 of the
/// source's ~30 keys, via acicstance-app's `app/screens/schoolSupplies/
/// icons.tsx`. The rest of `SS_ICON` (soap, tissue, mask, etc.) belongs to
/// Hygiene/Reviewer Hub/Academic Contest/DRRM item data that later phases
/// own; adding those keys here now would be inventing ahead of scope, so
/// this file grows the same way `screens/inventory/icons.dart` did in
/// Phase 9 — one phase's worth of keys at a time.
library;

import 'package:flutter/material.dart';

Paint _stroke(Color color, double width, double scale) => Paint()
  ..color = color
  ..strokeWidth = width * scale
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// Looks up a School Supplies item's icon by key — ports `ssSvg(key)`
/// (~line 2349 of INDEX.HTML).
Widget ssIcon(String key, Color color, {double size = 22}) {
  switch (key) {
    case 'pen':
      return CustomPaint(size: Size(size, size), painter: _PenPainter(color));
    case 'book':
      return CustomPaint(size: Size(size, size), painter: _BookPainter(color));
    case 'folder':
      return CustomPaint(size: Size(size, size), painter: _FolderPainter(color));
    case 'envelope':
      return CustomPaint(size: Size(size, size), painter: _EnvelopePainter(color));
    case 'droplet':
      return CustomPaint(size: Size(size, size), painter: _DropletPainter(color));
    case 'scissors':
      return CustomPaint(size: Size(size, size), painter: _ScissorsPainter(color));
    case 'tape':
      return CustomPaint(size: Size(size, size), painter: _TapePainter(color));
    case 'cards':
      return CustomPaint(size: Size(size, size), painter: _CardsPainter(color));
    case 'calculator':
      return CustomPaint(size: Size(size, size), painter: _CalculatorPainter(color));
    case 'ruler':
      return CustomPaint(size: Size(size, size), painter: _RulerPainter(color));
    case 'compass':
      return CustomPaint(size: Size(size, size), painter: _CompassPainter(color));
    case 'bag':
      return CustomPaint(size: Size(size, size), painter: _BagPainter(color));
    case 'umbrella':
      return CustomPaint(size: Size(size, size), painter: _UmbrellaPainter(color));
    case 'plug':
      return CustomPaint(size: Size(size, size), painter: _PlugPainter(color));
    case 'stapler':
      return CustomPaint(size: Size(size, size), painter: _StaplerPainter(color));
    default:
      return SizedBox(width: size, height: size);
  }
}

/// `.ss-mode-card`'s Borrowing glyph (~line 1438 of INDEX.HTML) — a box,
/// distinct from any `SS_ICON` key so it lives here rather than in the
/// lookup table above.
class BorrowBoxIcon extends StatelessWidget {
  const BorrowBoxIcon({super.key, required this.color, this.size = 24});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _BorrowBoxPainter(color));
}

class _PenPainter extends CustomPainter {
  _PenPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final path = Path()
      ..moveTo(12 * scale, 20 * scale)
      ..lineTo(21 * scale, 20 * scale)
      ..moveTo(16.5 * scale, 3.5 * scale)
      ..relativeCubicTo(1.1 * scale, -1.1 * scale, 2.9 * scale, -1.1 * scale, 3 * scale, 0)
      ..relativeCubicTo(1.1 * scale, 1.1 * scale, 1.1 * scale, 2.9 * scale, 0, 3 * scale)
      ..lineTo(7 * scale, 19 * scale)
      ..lineTo(3 * scale, 20 * scale)
      ..lineTo(4 * scale, 16 * scale)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PenPainter oldDelegate) => oldDelegate.color != color;
}

class _BookPainter extends CustomPainter {
  _BookPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final path = Path()
      ..moveTo(4 * scale, 19.5 * scale)
      ..cubicTo(4 * scale, 18.12 * scale, 5.12 * scale, 17 * scale, 6.5 * scale, 17 * scale)
      ..lineTo(20 * scale, 17 * scale)
      ..lineTo(20 * scale, 4 * scale)
      ..lineTo(6.5 * scale, 4 * scale)
      ..cubicTo(5.12 * scale, 4 * scale, 4 * scale, 5.12 * scale, 4 * scale, 6.5 * scale)
      ..lineTo(4 * scale, 19.5 * scale)
      ..close();
    canvas.drawPath(path, paint);
    canvas.drawLine(Offset(8 * scale, 8 * scale), Offset(16 * scale, 8 * scale), paint);
    canvas.drawLine(Offset(8 * scale, 12 * scale), Offset(13 * scale, 12 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant _BookPainter oldDelegate) => oldDelegate.color != color;
}

class _FolderPainter extends CustomPainter {
  _FolderPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final path = Path()
      ..moveTo(3 * scale, 7 * scale)
      ..cubicTo(3 * scale, 5.9 * scale, 3.9 * scale, 5 * scale, 5 * scale, 5 * scale)
      ..lineTo(9 * scale, 5 * scale)
      ..lineTo(11 * scale, 7 * scale)
      ..lineTo(19 * scale, 7 * scale)
      ..cubicTo(20.1 * scale, 7 * scale, 21 * scale, 7.9 * scale, 21 * scale, 9 * scale)
      ..lineTo(21 * scale, 18 * scale)
      ..cubicTo(21 * scale, 19.1 * scale, 20.1 * scale, 20 * scale, 19 * scale, 20 * scale)
      ..lineTo(5 * scale, 20 * scale)
      ..cubicTo(3.9 * scale, 20 * scale, 3 * scale, 19.1 * scale, 3 * scale, 18 * scale)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _FolderPainter oldDelegate) => oldDelegate.color != color;
}

class _EnvelopePainter extends CustomPainter {
  _EnvelopePainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final rect = Rect.fromLTWH(3 * scale, 5 * scale, 18 * scale, 14 * scale);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(2 * scale)), paint);
    final flap = Path()
      ..moveTo(3 * scale, 7 * scale)
      ..lineTo(12 * scale, 13 * scale)
      ..lineTo(21 * scale, 7 * scale);
    canvas.drawPath(flap, paint);
  }

  @override
  bool shouldRepaint(covariant _EnvelopePainter oldDelegate) => oldDelegate.color != color;
}

class _DropletPainter extends CustomPainter {
  _DropletPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final path = Path()
      ..moveTo(12 * scale, 2 * scale)
      ..cubicTo(12 * scale, 2 * scale, 17 * scale, 7.5 * scale, 17 * scale, 12 * scale)
      ..cubicTo(17 * scale, 14.76 * scale, 14.76 * scale, 17 * scale, 12 * scale, 17 * scale)
      ..cubicTo(9.24 * scale, 17 * scale, 7 * scale, 14.76 * scale, 7 * scale, 12 * scale)
      ..cubicTo(7 * scale, 7.5 * scale, 12 * scale, 2 * scale, 12 * scale, 2 * scale)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _DropletPainter oldDelegate) => oldDelegate.color != color;
}

class _ScissorsPainter extends CustomPainter {
  _ScissorsPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    canvas.drawCircle(Offset(6 * scale, 6 * scale), 3 * scale, paint);
    canvas.drawCircle(Offset(6 * scale, 18 * scale), 3 * scale, paint);
    canvas.drawLine(Offset(8.5 * scale, 8.5 * scale), Offset(20 * scale, 20 * scale), paint);
    canvas.drawLine(Offset(20 * scale, 4 * scale), Offset(8.5 * scale, 15.5 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant _ScissorsPainter oldDelegate) => oldDelegate.color != color;
}

class _TapePainter extends CustomPainter {
  _TapePainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    canvas.drawCircle(Offset(12 * scale, 12 * scale), 8 * scale, paint);
    canvas.drawCircle(Offset(12 * scale, 12 * scale), 3 * scale, paint);
  }

  @override
  bool shouldRepaint(covariant _TapePainter oldDelegate) => oldDelegate.color != color;
}

class _CardsPainter extends CustomPainter {
  _CardsPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final back = Rect.fromLTWH(3 * scale, 6 * scale, 13 * scale, 9 * scale);
    canvas.drawRRect(RRect.fromRectAndRadius(back, Radius.circular(1.5 * scale)), paint);
    final front = Rect.fromLTWH(8 * scale, 10 * scale, 13 * scale, 9 * scale);
    canvas.drawRRect(RRect.fromRectAndRadius(front, Radius.circular(1.5 * scale)), paint);
  }

  @override
  bool shouldRepaint(covariant _CardsPainter oldDelegate) => oldDelegate.color != color;
}

class _CalculatorPainter extends CustomPainter {
  _CalculatorPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final body = Rect.fromLTWH(5 * scale, 2 * scale, 14 * scale, 20 * scale);
    canvas.drawRRect(RRect.fromRectAndRadius(body, Radius.circular(2 * scale)), paint);
    canvas.drawLine(Offset(9 * scale, 6 * scale), Offset(15 * scale, 6 * scale), paint);
    for (final dy in [11.0, 15.0]) {
      for (final dx in [9.0, 12.0, 15.0]) {
        canvas.drawCircle(Offset(dx * scale, dy * scale), 0.35 * scale, Paint()..color = color);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CalculatorPainter oldDelegate) => oldDelegate.color != color;
}

class _RulerPainter extends CustomPainter {
  _RulerPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final path = Path()
      ..moveTo(3 * scale, 17 * scale)
      ..lineTo(17 * scale, 3 * scale)
      ..lineTo(21 * scale, 7 * scale)
      ..lineTo(7 * scale, 21 * scale)
      ..close();
    canvas.drawPath(path, paint);
    canvas.drawLine(Offset(13 * scale, 7 * scale), Offset(15 * scale, 9 * scale), paint);
    canvas.drawLine(Offset(10 * scale, 10 * scale), Offset(12 * scale, 12 * scale), paint);
    canvas.drawLine(Offset(7 * scale, 13 * scale), Offset(9 * scale, 15 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant _RulerPainter oldDelegate) => oldDelegate.color != color;
}

class _CompassPainter extends CustomPainter {
  _CompassPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    canvas.drawCircle(Offset(12 * scale, 5 * scale), 1.6 * scale, paint);
    final path = Path()
      ..moveTo(12 * scale, 6.5 * scale)
      ..lineTo(6 * scale, 20 * scale)
      ..lineTo(18 * scale, 20 * scale)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CompassPainter oldDelegate) => oldDelegate.color != color;
}

class _BagPainter extends CustomPainter {
  _BagPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final path = Path()
      ..moveTo(6 * scale, 8 * scale)
      ..lineTo(18 * scale, 8 * scale)
      ..lineTo(19 * scale, 20 * scale)
      ..lineTo(5 * scale, 20 * scale)
      ..close();
    canvas.drawPath(path, paint);
    final handle = Path()
      ..moveTo(9 * scale, 8 * scale)
      ..lineTo(9 * scale, 6 * scale)
      ..cubicTo(9 * scale, 4.34 * scale, 10.34 * scale, 3 * scale, 12 * scale, 3 * scale)
      ..cubicTo(13.66 * scale, 3 * scale, 15 * scale, 4.34 * scale, 15 * scale, 6 * scale)
      ..lineTo(15 * scale, 8 * scale);
    canvas.drawPath(handle, paint);
  }

  @override
  bool shouldRepaint(covariant _BagPainter oldDelegate) => oldDelegate.color != color;
}

class _UmbrellaPainter extends CustomPainter {
  _UmbrellaPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final arc = Path()
      ..moveTo(3 * scale, 12 * scale)
      ..arcToPoint(Offset(21 * scale, 12 * scale), radius: Radius.circular(9 * scale));
    canvas.drawPath(arc, paint);
    final path = Path()
      ..moveTo(12 * scale, 12 * scale)
      ..lineTo(12 * scale, 19 * scale)
      ..cubicTo(12 * scale, 20 * scale, 10.5 * scale, 20.85 * scale, 9 * scale, 20.7 * scale);
    canvas.drawPath(path, paint);
    canvas.drawLine(Offset(12 * scale, 3 * scale), Offset(12 * scale, 5 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant _UmbrellaPainter oldDelegate) => oldDelegate.color != color;
}

class _PlugPainter extends CustomPainter {
  _PlugPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    canvas.drawLine(Offset(8 * scale, 3 * scale), Offset(8 * scale, 7 * scale), paint);
    canvas.drawLine(Offset(16 * scale, 3 * scale), Offset(16 * scale, 7 * scale), paint);
    final body = Path()
      ..moveTo(6 * scale, 7 * scale)
      ..lineTo(18 * scale, 7 * scale)
      ..lineTo(17 * scale, 13 * scale)
      ..cubicTo(17 * scale, 15.76 * scale, 14.76 * scale, 18 * scale, 12 * scale, 18 * scale)
      ..cubicTo(9.24 * scale, 18 * scale, 7 * scale, 15.76 * scale, 7 * scale, 13 * scale)
      ..close();
    canvas.drawPath(body, paint);
    canvas.drawLine(Offset(12 * scale, 18 * scale), Offset(12 * scale, 22 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant _PlugPainter oldDelegate) => oldDelegate.color != color;
}

class _StaplerPainter extends CustomPainter {
  _StaplerPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final path = Path()
      ..moveTo(3 * scale, 17 * scale)
      ..lineTo(21 * scale, 17 * scale)
      ..lineTo(19 * scale, 9 * scale)
      ..lineTo(5 * scale, 9 * scale)
      ..close();
    canvas.drawPath(path, paint);
    final base = Path()
      ..moveTo(4 * scale, 17 * scale)
      ..lineTo(4 * scale, 20 * scale)
      ..lineTo(20 * scale, 20 * scale)
      ..lineTo(20 * scale, 17 * scale);
    canvas.drawPath(base, paint);
    final hinge = Path()
      ..moveTo(9 * scale, 9 * scale)
      ..lineTo(9 * scale, 6 * scale)
      ..cubicTo(9 * scale, 4.9 * scale, 9.9 * scale, 4 * scale, 11 * scale, 4 * scale)
      ..lineTo(13 * scale, 4 * scale)
      ..cubicTo(14.1 * scale, 4 * scale, 15 * scale, 4.9 * scale, 15 * scale, 6 * scale)
      ..lineTo(15 * scale, 9 * scale);
    canvas.drawPath(hinge, paint);
  }

  @override
  bool shouldRepaint(covariant _StaplerPainter oldDelegate) => oldDelegate.color != color;
}

class _BorrowBoxPainter extends CustomPainter {
  _BorrowBoxPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final lid = Rect.fromLTWH(3 * scale, 4 * scale, 18 * scale, 5 * scale);
    canvas.drawRRect(RRect.fromRectAndRadius(lid, Radius.circular(1.5 * scale)), paint);
    final path = Path()
      ..moveTo(5 * scale, 9 * scale)
      ..lineTo(5 * scale, 18 * scale)
      ..cubicTo(5 * scale, 19.1 * scale, 5.9 * scale, 20 * scale, 7 * scale, 20 * scale)
      ..lineTo(17 * scale, 20 * scale)
      ..cubicTo(18.1 * scale, 20 * scale, 19 * scale, 19.1 * scale, 19 * scale, 18 * scale)
      ..lineTo(19 * scale, 9 * scale);
    canvas.drawPath(path, paint);
    canvas.drawLine(Offset(10 * scale, 13 * scale), Offset(14 * scale, 13 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant _BorrowBoxPainter oldDelegate) => oldDelegate.color != color;
}
