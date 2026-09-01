/// Ports the subset of `SS_ICON` (INDEX.HTML ~line 2307-2347) actually used
/// by `drrmQuickActionsData`/`drrmResources`, via acicstance-app's
/// `app/screens/drrm/icons.tsx` — scoped to this screen the same
/// incremental way every other icon set in this migration has been.
/// `archive` and `mapicon` are each used twice (once in Quick Actions, once
/// in the resource grid) — a single lookup covers both call sites.
library;

import 'package:flutter/material.dart';

Paint _stroke(Color color, double width, double scale) => Paint()
  ..color = color
  ..strokeWidth = width * scale
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// Looks up a DRRM quick-action or resource icon by key — ports `ssSvg(key)`
/// / the inline `SS_ICON[qa.icon]` usage (~line 2349/2915 of INDEX.HTML).
Widget drrmIcon(String key, Color color, {double size = 22}) {
  switch (key) {
    case 'archive':
      return CustomPaint(size: Size(size, size), painter: _ArchivePainter(color));
    case 'mapicon':
      return CustomPaint(size: Size(size, size), painter: _MapPainter(color));
    case 'phone':
      return CustomPaint(size: Size(size, size), painter: _PhonePainter(color));
    case 'medkit':
      return CustomPaint(size: Size(size, size), painter: _MedkitPainter(color));
    case 'flashlight':
      return CustomPaint(size: Size(size, size), painter: _FlashlightPainter(color));
    case 'whistle':
      return CustomPaint(size: Size(size, size), painter: _WhistlePainter(color));
    case 'examdoc':
      return CustomPaint(size: Size(size, size), painter: _ExamDocPainter(color));
    case 'blanket':
      return CustomPaint(size: Size(size, size), painter: _BlanketPainter(color));
    case 'plug':
      return CustomPaint(size: Size(size, size), painter: _PlugPainter(color));
    case 'bottle':
      return CustomPaint(size: Size(size, size), painter: _BottlePainter(color));
    case 'tape':
      return CustomPaint(size: Size(size, size), painter: _TapePainter(color));
    case 'pill':
      return CustomPaint(size: Size(size, size), painter: _PillPainter(color));
    default:
      return SizedBox(width: size, height: size);
  }
}

class _ArchivePainter extends CustomPainter {
  _ArchivePainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final path = Path()
      ..moveTo(21 * scale, 8 * scale)
      ..lineTo(21 * scale, 21 * scale)
      ..lineTo(3 * scale, 21 * scale)
      ..lineTo(3 * scale, 8 * scale);
    canvas.drawPath(path, paint);
    canvas.drawRect(Rect.fromLTWH(1 * scale, 3 * scale, 22 * scale, 5 * scale), paint);
    canvas.drawLine(Offset(10 * scale, 12 * scale), Offset(14 * scale, 12 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant _ArchivePainter oldDelegate) => oldDelegate.color != color;
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final path = Path()
      ..moveTo(9 * scale, 20 * scale)
      ..lineTo(4 * scale, 18 * scale)
      ..lineTo(4 * scale, 4 * scale)
      ..lineTo(9 * scale, 6 * scale)
      ..lineTo(15 * scale, 4 * scale)
      ..lineTo(20 * scale, 6 * scale)
      ..lineTo(20 * scale, 20 * scale)
      ..lineTo(15 * scale, 18 * scale)
      ..close();
    canvas.drawPath(path, paint);
    canvas.drawLine(Offset(9 * scale, 6 * scale), Offset(9 * scale, 20 * scale), paint);
    canvas.drawLine(Offset(15 * scale, 4 * scale), Offset(15 * scale, 18 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant _MapPainter oldDelegate) => oldDelegate.color != color;
}

class _PhonePainter extends CustomPainter {
  _PhonePainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final path = Path()
      ..moveTo(22 * scale, 16.9 * scale)
      ..lineTo(22 * scale, 19.9 * scale)
      ..cubicTo(22 * scale, 21.02 * scale, 20.9 * scale, 21.9 * scale, 19.8 * scale, 21.9 * scale)
      ..cubicTo(15.9 * scale, 21.6 * scale, 12.2 * scale, 20.3 * scale, 11.2 * scale, 18.8 * scale)
      ..cubicTo(9.1 * scale, 17.0 * scale, 7.3 * scale, 14.9 * scale, 5.2 * scale, 12.8 * scale)
      ..cubicTo(3.7 * scale, 10.8 * scale, 2.4 * scale, 7.1 * scale, 2.1 * scale, 4.2 * scale)
      ..cubicTo(2.1 * scale, 3.1 * scale, 2.9 * scale, 2 * scale, 4.1 * scale, 2 * scale)
      ..lineTo(7.1 * scale, 2 * scale)
      ..cubicTo(8.1 * scale, 2 * scale, 9.1 * scale, 2.7 * scale, 9.1 * scale, 3.7 * scale)
      ..cubicTo(9.2 * scale, 4.7 * scale, 9.4 * scale, 5.7 * scale, 9.7 * scale, 6.6 * scale)
      ..cubicTo(9.9 * scale, 7.3 * scale, 9.7 * scale, 8.1 * scale, 9.2 * scale, 8.7 * scale)
      ..lineTo(8 * scale, 9.9 * scale)
      ..cubicTo(9.5 * scale, 13 * scale, 11 * scale, 14.5 * scale, 14 * scale, 15.9 * scale)
      ..lineTo(15.2 * scale, 14.7 * scale)
      ..cubicTo(15.9 * scale, 14.2 * scale, 16.7 * scale, 14 * scale, 17.4 * scale, 14.3 * scale)
      ..cubicTo(18.3 * scale, 14.6 * scale, 19.3 * scale, 14.8 * scale, 20.3 * scale, 14.9 * scale)
      ..cubicTo(21.3 * scale, 14.9 * scale, 22 * scale, 15.9 * scale, 22 * scale, 16.9 * scale)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PhonePainter oldDelegate) => oldDelegate.color != color;
}

class _MedkitPainter extends CustomPainter {
  _MedkitPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(3 * scale, 3 * scale, 18 * scale, 18 * scale), Radius.circular(3 * scale)),
      paint,
    );
    canvas.drawLine(Offset(12 * scale, 8 * scale), Offset(12 * scale, 16 * scale), paint);
    canvas.drawLine(Offset(8 * scale, 12 * scale), Offset(16 * scale, 12 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant _MedkitPainter oldDelegate) => oldDelegate.color != color;
}

class _FlashlightPainter extends CustomPainter {
  _FlashlightPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(9 * scale, 9 * scale, 6 * scale, 11 * scale), Radius.circular(1 * scale)),
      paint,
    );
    final path = Path()
      ..moveTo(9 * scale, 9 * scale)
      ..lineTo(10.5 * scale, 5 * scale)
      ..lineTo(13.5 * scale, 5 * scale)
      ..lineTo(15 * scale, 9 * scale);
    canvas.drawPath(path, paint);
    canvas.drawLine(Offset(12 * scale, 2 * scale), Offset(12 * scale, 5 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant _FlashlightPainter oldDelegate) => oldDelegate.color != color;
}

class _WhistlePainter extends CustomPainter {
  _WhistlePainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    canvas.drawCircle(Offset(9 * scale, 14 * scale), 5 * scale, paint);
    final path = Path()
      ..moveTo(14 * scale, 14 * scale)
      ..lineTo(20 * scale, 14 * scale)
      ..lineTo(22 * scale, 11 * scale);
    canvas.drawPath(path, paint);
    canvas.drawCircle(Offset(9 * scale, 14 * scale), 1.4 * scale, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _WhistlePainter oldDelegate) => oldDelegate.color != color;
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

class _BlanketPainter extends CustomPainter {
  _BlanketPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(3 * scale, 6 * scale, 18 * scale, 14 * scale), Radius.circular(2 * scale)),
      paint,
    );
    canvas.drawLine(Offset(3 * scale, 11 * scale), Offset(21 * scale, 11 * scale), paint);
    canvas.drawLine(Offset(8 * scale, 6 * scale), Offset(8 * scale, 11 * scale), paint);
    canvas.drawLine(Offset(14 * scale, 6 * scale), Offset(14 * scale, 11 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant _BlanketPainter oldDelegate) => oldDelegate.color != color;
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

class _BottlePainter extends CustomPainter {
  _BottlePainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final path = Path()
      ..moveTo(10 * scale, 2 * scale)
      ..lineTo(14 * scale, 2 * scale)
      ..lineTo(14 * scale, 5 * scale)
      ..lineTo(16 * scale, 7 * scale)
      ..lineTo(16 * scale, 20 * scale)
      ..cubicTo(16 * scale, 20.55 * scale, 15.55 * scale, 21 * scale, 15 * scale, 21 * scale)
      ..lineTo(9 * scale, 21 * scale)
      ..cubicTo(8.45 * scale, 21 * scale, 8 * scale, 20.55 * scale, 8 * scale, 20 * scale)
      ..lineTo(8 * scale, 7 * scale)
      ..lineTo(10 * scale, 5 * scale)
      ..close();
    canvas.drawPath(path, paint);
    canvas.drawLine(Offset(9 * scale, 12 * scale), Offset(15 * scale, 12 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant _BottlePainter oldDelegate) => oldDelegate.color != color;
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

class _PillPainter extends CustomPainter {
  _PillPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(4 * scale, 9 * scale, 16 * scale, 6 * scale), Radius.circular(3 * scale)),
      paint,
    );
    canvas.drawLine(Offset(12 * scale, 9 * scale), Offset(12 * scale, 15 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant _PillPainter oldDelegate) => oldDelegate.color != color;
}
