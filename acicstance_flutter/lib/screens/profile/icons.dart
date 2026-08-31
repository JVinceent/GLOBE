import 'package:flutter/material.dart';

/// Ports the Profile screen's `.profile-row-icon`/`.profile-mini` glyphs
/// (~line 1219-1277 of INDEX.HTML) not already built elsewhere, via
/// acicstance-app's `app/screens/profile/icons.tsx`. Every icon here is
/// 17x17 (the `.profile-row-icon` glyph size) unless given a custom `size`,
/// drawn on a 24x24 viewBox with a 2px stroke — matching the source's
/// `currentColor` convention via a `color` parameter instead.
Paint _stroke(Color color, double width, double scale) => Paint()
  ..color = color
  ..strokeWidth = width * scale
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// History shortcut (`#profileToHistory`, ~line 1224) — a small archive box.
class HistoryIcon extends StatelessWidget {
  const HistoryIcon({super.key, required this.color, this.size = 20});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _HistoryPainter(color));
}

class _HistoryPainter extends CustomPainter {
  _HistoryPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 2, scale);
    final box = Rect.fromLTWH(3.5 * scale, 7 * scale, 17 * scale, 13 * scale);
    canvas.drawRRect(RRect.fromRectAndRadius(box, Radius.circular(2 * scale)), paint);
    final handle = Path()
      ..moveTo(8 * scale, 7 * scale)
      ..lineTo(8 * scale, 5.5 * scale)
      ..cubicTo(8 * scale, 4.12 * scale, 9.12 * scale, 3 * scale, 10.5 * scale, 3 * scale)
      ..lineTo(13.5 * scale, 3 * scale)
      ..cubicTo(14.88 * scale, 3 * scale, 16 * scale, 4.12 * scale, 16 * scale, 5.5 * scale)
      ..lineTo(16 * scale, 7 * scale);
    canvas.drawPath(handle, paint);
    canvas.drawLine(Offset(3.5 * scale, 11.5 * scale), Offset(20.5 * scale, 11.5 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant _HistoryPainter old) => old.color != color;
}

/// "Personal details" row icon (~line 1233).
class PersonIcon extends StatelessWidget {
  const PersonIcon({super.key, required this.color, this.size = 17});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _PersonPainter(color));
}

class _PersonPainter extends CustomPainter {
  _PersonPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 2, scale);
    canvas.drawCircle(Offset(12 * scale, 8 * scale), 4 * scale, paint);
    final shoulders = Path()
      ..moveTo(4 * scale, 21 * scale)
      ..cubicTo(4 * scale, 17 * scale, 7.5 * scale, 14 * scale, 12 * scale, 14 * scale)
      ..cubicTo(16.5 * scale, 14 * scale, 20 * scale, 17 * scale, 20 * scale, 21 * scale);
    canvas.drawPath(shoulders, paint);
  }

  @override
  bool shouldRepaint(covariant _PersonPainter old) => old.color != color;
}

/// "Linked accounts" row icon (~line 1238).
class LinkedAccountsIcon extends StatelessWidget {
  const LinkedAccountsIcon({super.key, required this.color, this.size = 17});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _LinkedAccountsPainter(color));
}

class _LinkedAccountsPainter extends CustomPainter {
  _LinkedAccountsPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 2, scale);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(3 * scale, 8 * scale, 9 * scale, 9 * scale), Radius.circular(2.5 * scale)),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(12 * scale, 7 * scale, 9 * scale, 9 * scale), Radius.circular(2.5 * scale)),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _LinkedAccountsPainter old) => old.color != color;
}

/// "Feedback & Referral" row icon (~line 1247) — same chat-bubble path as
/// the source's `INV_ICON.chat` (Phase 9 scope, not yet ported there).
class ChatIcon extends StatelessWidget {
  const ChatIcon({super.key, required this.color, this.size = 17});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _ChatPainter(color));
}

class _ChatPainter extends CustomPainter {
  _ChatPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 2, scale);
    final bubble = Path()
      ..moveTo(21 * scale, 11.5 * scale)
      ..cubicTo(21 * scale, 14.13 * scale, 20.68 * scale, 14.87 * scale, 20.1 * scale, 15.3 * scale)
      ..cubicTo(19.24 * scale, 18.13 * scale, 16.62 * scale, 20 * scale, 12.5 * scale, 20 * scale)
      ..cubicTo(11.18 * scale, 20 * scale, 9.93 * scale, 19.71 * scale, 8.7 * scale, 19.1 * scale)
      ..lineTo(3 * scale, 21 * scale)
      ..lineTo(4.9 * scale, 15.3 * scale)
      ..cubicTo(4.29 * scale, 14.07 * scale, 4 * scale, 12.82 * scale, 4 * scale, 11.5 * scale)
      ..cubicTo(4 * scale, 7.38 * scale, 6.87 * scale, 4.76 * scale, 9.7 * scale, 3.9 * scale)
      ..cubicTo(10.13 * scale, 3.32 * scale, 10.87 * scale, 3 * scale, 12.5 * scale, 3 * scale)
      ..lineTo(13 * scale, 3 * scale)
      ..cubicTo(17.42 * scale, 3 * scale, 21 * scale, 6.58 * scale, 21 * scale, 11 * scale)
      ..lineTo(21 * scale, 11.5 * scale)
      ..close();
    canvas.drawPath(bubble, paint);
  }

  @override
  bool shouldRepaint(covariant _ChatPainter old) => old.color != color;
}

/// "Dark mode" row icon (~line 1256).
class MoonIcon extends StatelessWidget {
  const MoonIcon({super.key, required this.color, this.size = 17});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _MoonPainter(color));
}

class _MoonPainter extends CustomPainter {
  _MoonPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 2, scale);
    final crescent = Path()
      ..moveTo(20 * scale, 14.5 * scale)
      ..cubicTo(20 * scale, 19.19 * scale, 16.19 * scale, 23 * scale, 11.5 * scale, 23 * scale)
      ..cubicTo(6.81 * scale, 23 * scale, 3 * scale, 19.19 * scale, 3 * scale, 14.5 * scale)
      ..cubicTo(3 * scale, 9.81 * scale, 6.81 * scale, 6 * scale, 11.5 * scale, 6 * scale)
      ..cubicTo(10.06 * scale, 8.42 * scale, 10.36 * scale, 11.44 * scale, 12.36 * scale, 13.44 * scale)
      ..cubicTo(14.36 * scale, 15.44 * scale, 17.38 * scale, 15.74 * scale, 20 * scale, 14.5 * scale)
      ..close();
    canvas.drawPath(crescent, paint);
  }

  @override
  bool shouldRepaint(covariant _MoonPainter old) => old.color != color;
}

/// "Push notifications" row icon (~line 1264).
class BellIcon extends StatelessWidget {
  const BellIcon({super.key, required this.color, this.size = 17});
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
    final paint = _stroke(color, 2, scale);
    final body = Path()
      ..moveTo(18 * scale, 8 * scale)
      ..cubicTo(18 * scale, 4.69 * scale, 15.31 * scale, 2 * scale, 12 * scale, 2 * scale)
      ..cubicTo(8.69 * scale, 2 * scale, 6 * scale, 4.69 * scale, 6 * scale, 8 * scale)
      ..cubicTo(6 * scale, 12.5 * scale, 4 * scale, 14 * scale, 4 * scale, 14 * scale)
      ..lineTo(20 * scale, 14 * scale)
      ..cubicTo(20 * scale, 14 * scale, 18 * scale, 12.5 * scale, 18 * scale, 8 * scale)
      ..close();
    canvas.drawPath(body, paint);
    final clapper = Path()
      ..moveTo(10.3 * scale, 20 * scale)
      ..cubicTo(10.3 * scale, 21 * scale, 11.06 * scale, 21.8 * scale, 12 * scale, 21.8 * scale)
      ..cubicTo(12.94 * scale, 21.8 * scale, 13.7 * scale, 21 * scale, 13.7 * scale, 20 * scale);
    canvas.drawPath(clapper, paint);
  }

  @override
  bool shouldRepaint(covariant _BellPainter old) => old.color != color;
}

/// "Language" row icon (~line 1272).
class GlobeIcon extends StatelessWidget {
  const GlobeIcon({super.key, required this.color, this.size = 17});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _GlobePainter(color));
}

class _GlobePainter extends CustomPainter {
  _GlobePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 2, scale);
    canvas.drawCircle(Offset(12 * scale, 12 * scale), 8.5 * scale, paint);
    final meridian = Path()
      ..moveTo(12 * scale, 3.5 * scale)
      ..cubicTo(14.4 * scale, 5.8 * scale, 15.7 * scale, 8.8 * scale, 15.7 * scale, 12 * scale)
      ..cubicTo(15.7 * scale, 15.2 * scale, 14.4 * scale, 18.2 * scale, 12 * scale, 20.5 * scale)
      ..cubicTo(9.6 * scale, 18.2 * scale, 8.3 * scale, 15.2 * scale, 8.3 * scale, 12 * scale)
      ..cubicTo(8.3 * scale, 8.8 * scale, 9.6 * scale, 5.8 * scale, 12 * scale, 3.5 * scale)
      ..close();
    canvas.drawPath(meridian, paint);
    canvas.drawLine(Offset(3.5 * scale, 12 * scale), Offset(20.5 * scale, 12 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant _GlobePainter old) => old.color != color;
}

/// "Log out" row icon (~line 1277).
class LogoutIcon extends StatelessWidget {
  const LogoutIcon({super.key, required this.color, this.size = 17});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _LogoutPainter(color));
}

class _LogoutPainter extends CustomPainter {
  _LogoutPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 2, scale);
    final door = Path()
      ..moveTo(9 * scale, 21 * scale)
      ..lineTo(5 * scale, 21 * scale)
      ..cubicTo(3.9 * scale, 21 * scale, 3 * scale, 20.1 * scale, 3 * scale, 19 * scale)
      ..lineTo(3 * scale, 5 * scale)
      ..cubicTo(3 * scale, 3.9 * scale, 3.9 * scale, 3 * scale, 5 * scale, 3 * scale)
      ..lineTo(9 * scale, 3 * scale);
    canvas.drawPath(door, paint);
    final arrow = Path()
      ..moveTo(16 * scale, 17 * scale)
      ..lineTo(21 * scale, 12 * scale)
      ..lineTo(16 * scale, 7 * scale);
    canvas.drawPath(arrow, paint);
    canvas.drawLine(Offset(21 * scale, 12 * scale), Offset(9 * scale, 12 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant _LogoutPainter old) => old.color != color;
}
