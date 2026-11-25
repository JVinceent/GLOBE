import 'package:flutter/material.dart';

/// Ports the Quick Access + service icons (~line 1086-1097 and 1852-1878 of
/// INDEX.HTML), via acicstance-app's `app/screens/home/icons.tsx`. Drawn
/// with [CustomPainter] rather than pulling in a full SVG dependency for
/// simple 22-27px glyphs.
class NotificationBellIcon extends StatelessWidget {
  const NotificationBellIcon({super.key, required this.color, this.size = 22});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _BellPainter(color));
}

class _BellPainter extends CustomPainter {
  _BellPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final body = Path()
      ..moveTo(5 * scale, 16 * scale)
      ..lineTo(5 * scale, 10.5 * scale)
      ..cubicTo(5 * scale, 6.9 * scale, 8.13 * scale, 4 * scale, 12 * scale, 4 * scale)
      ..cubicTo(15.87 * scale, 4 * scale, 19 * scale, 6.9 * scale, 19 * scale, 10.5 * scale)
      ..lineTo(19 * scale, 16 * scale)
      ..lineTo(21 * scale, 18.5 * scale)
      ..lineTo(3 * scale, 18.5 * scale)
      ..close();
    canvas.drawPath(body, paint);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(12 * scale, 20.5 * scale), radius: 2 * scale),
      0,
      3.14159,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _BellPainter old) => old.color != color;
}

Paint _stroke(Color color, double width, double scale) => Paint()
  ..color = color
  ..strokeWidth = width * scale
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// Quick Access icons — always blueLight regardless of theme, matching the
/// source's `stroke="var(--blue-light)"`.
Widget quickAccessIcon(String key, Color color, {double size = 27}) {
  switch (key) {
    case 'inventory':
      return CustomPaint(size: Size(size, size), painter: _InventoryPainter(color));
    case 'rewardHistory':
      return CustomPaint(size: Size(size, size), painter: _RewardHistoryPainter(color));
    case 'faqs':
      return CustomPaint(size: Size(size, size), painter: _FaqsPainter(color));
    default:
      return SizedBox(width: size, height: size);
  }
}

class _InventoryPainter extends CustomPainter {
  _InventoryPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    final box = Rect.fromLTWH(3 * scale, 4 * scale, 18 * scale, 5 * scale);
    canvas.drawRRect(RRect.fromRectAndRadius(box, Radius.circular(1.5 * scale)), paint);
    final body = Path()
      ..moveTo(5 * scale, 9 * scale)
      ..lineTo(5 * scale, 18 * scale)
      ..arcToPoint(Offset(7 * scale, 20 * scale), radius: Radius.circular(2 * scale))
      ..lineTo(17 * scale, 20 * scale)
      ..arcToPoint(Offset(19 * scale, 18 * scale), radius: Radius.circular(2 * scale))
      ..lineTo(19 * scale, 9 * scale);
    canvas.drawPath(body, paint);
    canvas.drawLine(Offset(10 * scale, 13 * scale), Offset(14 * scale, 13 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant _InventoryPainter old) => old.color != color;
}

class _RewardHistoryPainter extends CustomPainter {
  _RewardHistoryPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    canvas.drawCircle(Offset(12 * scale, 12 * scale), 9 * scale, paint);
    final hand = Path()
      ..moveTo(12 * scale, 7 * scale)
      ..lineTo(12 * scale, 12 * scale)
      ..lineTo(15.5 * scale, 14 * scale);
    canvas.drawPath(hand, paint);
  }

  @override
  bool shouldRepaint(covariant _RewardHistoryPainter old) => old.color != color;
}

class _FaqsPainter extends CustomPainter {
  _FaqsPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 1.8, scale);
    canvas.drawCircle(Offset(12 * scale, 12 * scale), 9 * scale, paint);
    final hook = Path()
      ..moveTo(9.1 * scale, 9 * scale)
      ..cubicTo(9.4 * scale, 7.3 * scale, 10.9 * scale, 6.5 * scale, 12.4 * scale, 7 * scale)
      ..cubicTo(13.9 * scale, 7.5 * scale, 14.9 * scale, 8.9 * scale, 14.9 * scale, 10 * scale)
      ..cubicTo(14.9 * scale, 12 * scale, 12 * scale, 12.3 * scale, 12 * scale, 14.2 * scale);
    canvas.drawPath(hook, paint);
    canvas.drawCircle(Offset(12 * scale, 17.5 * scale), 0.1 * scale, paint..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant _FaqsPainter old) => old.color != color;
}

/// Each service's icon (~line 1852-1878 of INDEX.HTML), always white since
/// every service icon sits on its own gradient tile. Keyed by ServiceRoute
/// id from `data/fixture_data/services.dart`.
Widget serviceIcon(String id, {double size = 22}) {
  switch (id) {
    case 'printing':
      return CustomPaint(size: Size(size, size), painter: _PrintingPainter());
    case 'schoolSupplies':
      return CustomPaint(size: Size(size, size), painter: _SchoolSuppliesPainter());
    case 'hygiene':
      return CustomPaint(size: Size(size, size), painter: _HygienePainter());
    case 'reviewerHub':
      return CustomPaint(size: Size(size, size), painter: _ReviewerHubPainter());
    case 'tutoring':
      return CustomPaint(size: Size(size, size), painter: _TutoringPainter());
    case 'academicContest':
      return CustomPaint(size: Size(size, size), painter: _AcademicContestPainter());
    case 'drrm':
      return CustomPaint(size: Size(size, size), painter: _DrrmPainter());
    default:
      return SizedBox(width: size, height: size);
  }
}

class _PrintingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(Colors.white, 2, scale);
    final path = Path()
      ..moveTo(6 * scale, 9 * scale)
      ..lineTo(6 * scale, 2 * scale)
      ..lineTo(18 * scale, 2 * scale)
      ..lineTo(18 * scale, 9 * scale)
      ..moveTo(6 * scale, 18 * scale)
      ..lineTo(4 * scale, 18 * scale)
      ..arcToPoint(Offset(2 * scale, 16 * scale), radius: Radius.circular(2 * scale), clockwise: false)
      ..lineTo(2 * scale, 11 * scale)
      ..arcToPoint(Offset(4 * scale, 9 * scale), radius: Radius.circular(2 * scale), clockwise: false)
      ..lineTo(20 * scale, 9 * scale)
      ..arcToPoint(Offset(22 * scale, 11 * scale), radius: Radius.circular(2 * scale), clockwise: false)
      ..lineTo(22 * scale, 16 * scale)
      ..arcToPoint(Offset(20 * scale, 18 * scale), radius: Radius.circular(2 * scale), clockwise: false)
      ..lineTo(18 * scale, 18 * scale)
      ..moveTo(6 * scale, 14 * scale)
      ..lineTo(18 * scale, 14 * scale)
      ..lineTo(18 * scale, 22 * scale)
      ..lineTo(6 * scale, 22 * scale)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _SchoolSuppliesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(Colors.white, 2, scale);
    final path = Path()
      ..moveTo(12 * scale, 20 * scale)
      ..lineTo(21 * scale, 20 * scale)
      ..moveTo(16.5 * scale, 3.5 * scale)
      ..cubicTo(17.33 * scale, 2.67 * scale, 18.67 * scale, 2.67 * scale, 19.5 * scale, 3.5 * scale)
      ..cubicTo(20.33 * scale, 4.33 * scale, 20.33 * scale, 5.67 * scale, 19.5 * scale, 6.5 * scale)
      ..lineTo(7 * scale, 19 * scale)
      ..lineTo(3 * scale, 20 * scale)
      ..lineTo(4 * scale, 16 * scale)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _HygienePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(Colors.white, 2, scale);
    final drop = Path()
      ..moveTo(12 * scale, 2 * scale)
      ..cubicTo(12 * scale, 2 * scale, 17 * scale, 7.5 * scale, 17 * scale, 12 * scale)
      ..arcToPoint(Offset(7 * scale, 12 * scale), radius: Radius.circular(5 * scale))
      ..cubicTo(7 * scale, 7.5 * scale, 12 * scale, 2 * scale, 12 * scale, 2 * scale)
      ..close();
    canvas.drawPath(drop, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _ReviewerHubPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(Colors.white, 2, scale);
    final book = Path()
      ..moveTo(4 * scale, 19.5 * scale)
      ..arcToPoint(Offset(6.5 * scale, 17 * scale), radius: Radius.circular(2.5 * scale), clockwise: false)
      ..lineTo(20 * scale, 17 * scale)
      ..lineTo(20 * scale, 4 * scale)
      ..lineTo(6.5 * scale, 4 * scale)
      ..arcToPoint(Offset(4 * scale, 6.5 * scale), radius: Radius.circular(2.5 * scale), clockwise: false)
      ..lineTo(4 * scale, 19.5 * scale)
      ..close();
    canvas.drawPath(book, paint);
    canvas.drawLine(Offset(8 * scale, 8 * scale), Offset(16 * scale, 8 * scale), paint);
    canvas.drawLine(Offset(8 * scale, 12 * scale), Offset(13 * scale, 12 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _TutoringPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(Colors.white, 2, scale);
    canvas.drawCircle(Offset(9 * scale, 8 * scale), 3 * scale, paint);
    canvas.drawCircle(Offset(17 * scale, 8 * scale), 3 * scale, paint);
    final body = Path()
      ..moveTo(2 * scale, 21 * scale)
      ..cubicTo(2 * scale, 17.5 * scale, 5 * scale, 15 * scale, 9 * scale, 15 * scale)
      ..cubicTo(13 * scale, 15 * scale, 16 * scale, 17.5 * scale, 16 * scale, 21 * scale)
      ..moveTo(14 * scale, 15 * scale)
      ..cubicTo(17.3 * scale, 15 * scale, 20 * scale, 17.2 * scale, 20 * scale, 21 * scale);
    canvas.drawPath(body, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _AcademicContestPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(Colors.white, 2, scale);
    final trophy = Path()
      ..moveTo(8 * scale, 21 * scale)
      ..lineTo(16 * scale, 21 * scale)
      ..moveTo(12 * scale, 17 * scale)
      ..lineTo(12 * scale, 21 * scale)
      ..moveTo(7 * scale, 4 * scale)
      ..lineTo(17 * scale, 4 * scale)
      ..lineTo(17 * scale, 8 * scale)
      ..arcToPoint(Offset(7 * scale, 8 * scale), radius: Radius.circular(5 * scale))
      ..lineTo(7 * scale, 4 * scale)
      ..close();
    canvas.drawPath(trophy, paint);
    final leftHandle = Path()
      ..moveTo(7 * scale, 6 * scale)
      ..lineTo(4 * scale, 6 * scale)
      ..cubicTo(4 * scale, 8 * scale, 5 * scale, 10 * scale, 7 * scale, 10 * scale);
    canvas.drawPath(leftHandle, paint);
    final rightHandle = Path()
      ..moveTo(17 * scale, 6 * scale)
      ..lineTo(20 * scale, 6 * scale)
      ..cubicTo(20 * scale, 8 * scale, 19 * scale, 10 * scale, 17 * scale, 10 * scale);
    canvas.drawPath(rightHandle, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _DrrmPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(Colors.white, 2, scale);
    final shield = Path()
      ..moveTo(12 * scale, 2 * scale)
      ..lineTo(20 * scale, 6 * scale)
      ..lineTo(20 * scale, 12 * scale)
      ..cubicTo(20 * scale, 17 * scale, 16.5 * scale, 20.5 * scale, 12 * scale, 22 * scale)
      ..cubicTo(7.5 * scale, 20.5 * scale, 4 * scale, 17 * scale, 4 * scale, 12 * scale)
      ..lineTo(4 * scale, 6 * scale)
      ..close();
    canvas.drawPath(shield, paint);
    canvas.drawLine(Offset(12 * scale, 8 * scale), Offset(12 * scale, 13 * scale), paint);
    canvas.drawCircle(Offset(12 * scale, 16.5 * scale), 0.1 * scale, paint..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Filled 5-point star, used by the points card's rating icon.
class StarIcon extends StatelessWidget {
  const StarIcon({super.key, required this.color, this.size = 12});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _StarPainter(color));
}

class _StarPainter extends CustomPainter {
  _StarPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(12 * scale, 2 * scale)
      ..lineTo(14.9 * scale, 8.6 * scale)
      ..lineTo(22 * scale, 9.3 * scale)
      ..lineTo(16.6 * scale, 14 * scale)
      ..lineTo(18.2 * scale, 21 * scale)
      ..lineTo(12 * scale, 17.2 * scale)
      ..lineTo(5.8 * scale, 21 * scale)
      ..lineTo(7.4 * scale, 14 * scale)
      ..lineTo(2 * scale, 9.3 * scale)
      ..lineTo(9.1 * scale, 8.6 * scale)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _StarPainter old) => old.color != color;
}

class NotificationBadge extends StatelessWidget {
  const NotificationBadge({super.key, required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final label = count > 9 ? '9+' : '$count';
    return Container(
      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
      padding: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF0071E3),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700, height: 1.2),
      ),
    );
  }
}
class ChevronRightIcon extends StatelessWidget {
  const ChevronRightIcon({super.key, required this.color, this.size = 13});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Icon(Icons.chevron_right, size: size + 4, color: color);
}
