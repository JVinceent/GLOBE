/// Ports the subset of `SS_ICON` (INDEX.HTML ~line 2307-2347) actually used
/// by Phase 13's `hgItems`/`rhItems` fixtures — 12 of the source's ~30 keys,
/// grown the same incremental, phase-scoped way `screens/inventory/
/// icons.dart` (Phase 9) and `screens/school_supplies/icons.dart` (Phase 12)
/// did, via acicstance-app's `app/screens/resourceRequest/icons.tsx`.
/// `droplet` duplicates School Supplies' copy (Glue vs Alcohol/Sanitizer use
/// the same source glyph) — redefined locally here rather than
/// cross-imported, matching those phases' own precedent of self-contained,
/// per-screen-group icon files.
library;

import 'package:flutter/material.dart';

Paint _stroke(Color color, double width, double scale) => Paint()
  ..color = color
  ..strokeWidth = width * scale
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// Looks up a resource item's icon by key — ports `ssSvg(key)` (~line 2349
/// of INDEX.HTML).
Widget resourceIcon(String key, Color color, {double size = 22}) {
  switch (key) {
    case 'pad':
      return CustomPaint(size: Size(size, size), painter: _PadPainter(color));
    case 'soap':
      return CustomPaint(size: Size(size, size), painter: _SoapPainter(color));
    case 'droplet':
      return CustomPaint(size: Size(size, size), painter: _DropletPainter(color));
    case 'tissue':
      return CustomPaint(size: Size(size, size), painter: _TissuePainter(color));
    case 'mask':
      return CustomPaint(size: Size(size, size), painter: _MaskPainter(color));
    case 'toothbrush':
      return CustomPaint(size: Size(size, size), painter: _ToothbrushPainter(color));
    case 'book':
      return CustomPaint(size: Size(size, size), painter: _BookPainter(color));
    case 'examdoc':
      return CustomPaint(size: Size(size, size), painter: _ExamDocPainter(color));
    case 'openbook':
      return CustomPaint(size: Size(size, size), painter: _OpenBookPainter(color));
    case 'libraryshelf':
      return CustomPaint(size: Size(size, size), painter: _LibraryShelfPainter(color));
    case 'stackedfiles':
      return CustomPaint(size: Size(size, size), painter: _StackedFilesPainter(color));
    case 'playcircle':
      return CustomPaint(size: Size(size, size), painter: _PlayCirclePainter(color));
    default:
      return SizedBox(width: size, height: size);
  }
}

class _PadPainter extends CustomPainter {
  _PadPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final rect = Rect.fromLTWH(7 * scale, 3 * scale, 10 * scale, 18 * scale);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(5 * scale)), paint);
  }

  @override
  bool shouldRepaint(covariant _PadPainter oldDelegate) => oldDelegate.color != color;
}

class _SoapPainter extends CustomPainter {
  _SoapPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final rect = Rect.fromLTWH(4 * scale, 7 * scale, 16 * scale, 11 * scale);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(5 * scale)), paint);
    canvas.drawCircle(Offset(12 * scale, 12.5 * scale), 1 * scale, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SoapPainter oldDelegate) => oldDelegate.color != color;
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

class _TissuePainter extends CustomPainter {
  _TissuePainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final rect = Rect.fromLTWH(3 * scale, 9 * scale, 18 * scale, 10 * scale);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(2 * scale)), paint);
    final path = Path()
      ..moveTo(8 * scale, 9 * scale)
      ..cubicTo(9 * scale, 5.5 * scale, 10.5 * scale, 4 * scale, 12 * scale, 4 * scale)
      ..cubicTo(13.5 * scale, 4 * scale, 15 * scale, 5.5 * scale, 16 * scale, 9 * scale);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TissuePainter oldDelegate) => oldDelegate.color != color;
}

class _MaskPainter extends CustomPainter {
  _MaskPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final path = Path()
      ..moveTo(4 * scale, 9 * scale)
      ..cubicTo(6.5 * scale, 7.5 * scale, 9.5 * scale, 7 * scale, 12 * scale, 7 * scale)
      ..cubicTo(14.5 * scale, 7 * scale, 17.5 * scale, 7.5 * scale, 20 * scale, 9 * scale)
      ..lineTo(20 * scale, 13 * scale)
      ..cubicTo(20 * scale, 16.8 * scale, 15.8 * scale, 20 * scale, 12 * scale, 20 * scale)
      ..cubicTo(8.2 * scale, 20 * scale, 4 * scale, 16.8 * scale, 4 * scale, 13 * scale)
      ..close();
    canvas.drawPath(path, paint);
    canvas.drawLine(Offset(4 * scale, 12.5 * scale), Offset(20 * scale, 12.5 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant _MaskPainter oldDelegate) => oldDelegate.color != color;
}

class _ToothbrushPainter extends CustomPainter {
  _ToothbrushPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    canvas.drawLine(Offset(4 * scale, 20 * scale), Offset(9 * scale, 15 * scale), paint);
    final path = Path()
      ..moveTo(9 * scale, 15 * scale)
      ..lineTo(18.5 * scale, 5.5 * scale)
      ..relativeCubicTo(1.1 * scale, -1.1 * scale, 2.9 * scale, -1.1 * scale, 3 * scale, 0)
      ..lineTo(12 * scale, 18 * scale)
      ..close();
    canvas.drawPath(path, paint);
    canvas.drawLine(Offset(14.5 * scale, 8 * scale), Offset(17 * scale, 10.5 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant _ToothbrushPainter oldDelegate) => oldDelegate.color != color;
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

class _ExamDocPainter extends CustomPainter {
  _ExamDocPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final path = Path()
      ..moveTo(6 * scale, 2 * scale)
      ..lineTo(15 * scale, 2 * scale)
      ..lineTo(20 * scale, 7 * scale)
      ..lineTo(20 * scale, 22 * scale)
      ..lineTo(6 * scale, 22 * scale)
      ..close();
    canvas.drawPath(path, paint);
    final fold = Path()
      ..moveTo(15 * scale, 2 * scale)
      ..lineTo(15 * scale, 7 * scale)
      ..lineTo(20 * scale, 7 * scale);
    canvas.drawPath(fold, paint);
    final check = Path()
      ..moveTo(9 * scale, 13 * scale)
      ..lineTo(11 * scale, 15 * scale)
      ..lineTo(15 * scale, 11 * scale);
    canvas.drawPath(check, paint);
  }

  @override
  bool shouldRepaint(covariant _ExamDocPainter oldDelegate) => oldDelegate.color != color;
}

class _OpenBookPainter extends CustomPainter {
  _OpenBookPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final left = Path()
      ..moveTo(2 * scale, 5 * scale)
      ..cubicTo(5 * scale, 3.5 * scale, 8 * scale, 3.5 * scale, 11 * scale, 5 * scale)
      ..lineTo(11 * scale, 19 * scale)
      ..cubicTo(8 * scale, 17.5 * scale, 5 * scale, 17.5 * scale, 2 * scale, 19 * scale)
      ..close();
    canvas.drawPath(left, paint);
    final right = Path()
      ..moveTo(22 * scale, 5 * scale)
      ..cubicTo(19 * scale, 3.5 * scale, 16 * scale, 3.5 * scale, 13 * scale, 5 * scale)
      ..lineTo(13 * scale, 19 * scale)
      ..cubicTo(16 * scale, 17.5 * scale, 19 * scale, 17.5 * scale, 22 * scale, 19 * scale)
      ..close();
    canvas.drawPath(right, paint);
  }

  @override
  bool shouldRepaint(covariant _OpenBookPainter oldDelegate) => oldDelegate.color != color;
}

class _LibraryShelfPainter extends CustomPainter {
  _LibraryShelfPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(3 * scale, 16 * scale, 18 * scale, 4 * scale), Radius.circular(1 * scale)),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(4 * scale, 11 * scale, 16 * scale, 4 * scale), Radius.circular(1 * scale)),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(5 * scale, 6 * scale, 14 * scale, 4 * scale), Radius.circular(1 * scale)),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _LibraryShelfPainter oldDelegate) => oldDelegate.color != color;
}

class _StackedFilesPainter extends CustomPainter {
  _StackedFilesPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final top = Path()
      ..moveTo(4 * scale, 7 * scale)
      ..lineTo(12 * scale, 3 * scale)
      ..lineTo(20 * scale, 7 * scale)
      ..lineTo(12 * scale, 11 * scale)
      ..close();
    canvas.drawPath(top, paint);
    final mid = Path()
      ..moveTo(4 * scale, 12 * scale)
      ..lineTo(12 * scale, 16 * scale)
      ..lineTo(20 * scale, 12 * scale);
    canvas.drawPath(mid, paint);
    final bottom = Path()
      ..moveTo(4 * scale, 17 * scale)
      ..lineTo(12 * scale, 21 * scale)
      ..lineTo(20 * scale, 17 * scale);
    canvas.drawPath(bottom, paint);
  }

  @override
  bool shouldRepaint(covariant _StackedFilesPainter oldDelegate) => oldDelegate.color != color;
}

class _PlayCirclePainter extends CustomPainter {
  _PlayCirclePainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    canvas.drawCircle(Offset(12 * scale, 12 * scale), 9 * scale, paint);
    final tri = Path()
      ..moveTo(10 * scale, 8 * scale)
      ..lineTo(16 * scale, 12 * scale)
      ..lineTo(10 * scale, 16 * scale)
      ..close();
    canvas.drawPath(tri, paint);
  }

  @override
  bool shouldRepaint(covariant _PlayCirclePainter oldDelegate) => oldDelegate.color != color;
}
