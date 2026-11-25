import 'package:flutter/material.dart';
import '../profile/icons.dart' show ChatIcon;

/// Ports `INV_ICON` (~line 3136 of INDEX.HTML) — the inventory category icon
/// set, kept as its own self-contained namespace exactly like the source
/// does (a standalone set, separate from each service's own icon in
/// `data/fixture_data/services.dart`/`screens/home/icons.dart`, even where a
/// couple of shapes happen to look similar — printer/droplet/pencil/trophy
/// below are visually close to some service icons but are ported as
/// independent glyphs here, matching the source's own duplication rather
/// than coupling two unrelated icon sets to a coincidental shape match),
/// via acicstance-app's `app/screens/inventory/icons.tsx`. All default to
/// white — every current use is the white-on-gradient `.inv-cat-icon` tile;
/// the color parameter exists for Phase 10's differently-treated reuses
/// (`.inv-donated-tag`, `.inv-link-icon`).
Paint _stroke(Color color, double width, double scale) => Paint()
  ..color = color
  ..strokeWidth = width * scale
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

class WifiIcon extends StatelessWidget {
  const WifiIcon({super.key, this.color = Colors.white, this.size = 19});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _WifiPainter(color));
}

class _WifiPainter extends CustomPainter {
  _WifiPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 2, scale);
    final outer = Path()
      ..moveTo(5 * scale, 12.5 * scale)
      ..cubicTo(8.3 * scale, 8.4 * scale, 15.7 * scale, 8.4 * scale, 19.1 * scale, 12.5 * scale);
    canvas.drawPath(outer, paint);
    final mid = Path()
      ..moveTo(1.5 * scale, 9 * scale)
      ..cubicTo(6.9 * scale, 2.6 * scale, 17.1 * scale, 2.6 * scale, 22.5 * scale, 9 * scale);
    canvas.drawPath(mid, paint);
    final inner = Path()
      ..moveTo(8.5 * scale, 16.1 * scale)
      ..cubicTo(10.5 * scale, 14.1 * scale, 13.5 * scale, 14.1 * scale, 15.4 * scale, 16.1 * scale);
    canvas.drawPath(inner, paint);
    canvas.drawCircle(Offset(12 * scale, 20 * scale), 1.1 * scale, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _WifiPainter old) => old.color != color;
}

class InvPrinterIcon extends StatelessWidget {
  const InvPrinterIcon({super.key, this.color = Colors.white, this.size = 19});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _InvPrinterPainter(color));
}

class _InvPrinterPainter extends CustomPainter {
  _InvPrinterPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 2, scale);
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
  bool shouldRepaint(covariant _InvPrinterPainter old) => old.color != color;
}

class InvDropletIcon extends StatelessWidget {
  const InvDropletIcon({super.key, this.color = Colors.white, this.size = 19});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _InvDropletPainter(color));
}

class _InvDropletPainter extends CustomPainter {
  _InvDropletPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 2, scale);
    final drop = Path()
      ..moveTo(12 * scale, 2 * scale)
      ..cubicTo(12 * scale, 2 * scale, 17 * scale, 7.5 * scale, 17 * scale, 12 * scale)
      ..arcToPoint(Offset(7 * scale, 12 * scale), radius: Radius.circular(5 * scale))
      ..cubicTo(7 * scale, 7.5 * scale, 12 * scale, 2 * scale, 12 * scale, 2 * scale)
      ..close();
    canvas.drawPath(drop, paint);
  }

  @override
  bool shouldRepaint(covariant _InvDropletPainter old) => old.color != color;
}

class ArchiveIcon extends StatelessWidget {
  const ArchiveIcon({super.key, this.color = Colors.white, this.size = 19});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _ArchivePainter(color));
}

class _ArchivePainter extends CustomPainter {
  _ArchivePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 2, scale);
    final box = Path()
      ..moveTo(21 * scale, 8 * scale)
      ..lineTo(21 * scale, 21 * scale)
      ..lineTo(3 * scale, 21 * scale)
      ..lineTo(3 * scale, 8 * scale);
    canvas.drawPath(box, paint);
    canvas.drawRect(Rect.fromLTWH(1 * scale, 3 * scale, 22 * scale, 5 * scale), paint);
    canvas.drawLine(Offset(10 * scale, 12 * scale), Offset(14 * scale, 12 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant _ArchivePainter old) => old.color != color;
}

class InvPencilIcon extends StatelessWidget {
  const InvPencilIcon({super.key, this.color = Colors.white, this.size = 19});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _InvPencilPainter(color));
}

class _InvPencilPainter extends CustomPainter {
  _InvPencilPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 2, scale);
    canvas.drawLine(Offset(12 * scale, 20 * scale), Offset(21 * scale, 20 * scale), paint);
    final pencil = Path()
      ..moveTo(16.5 * scale, 3.5 * scale)
      ..cubicTo(17.33 * scale, 2.67 * scale, 18.67 * scale, 2.67 * scale, 19.5 * scale, 3.5 * scale)
      ..cubicTo(20.33 * scale, 4.33 * scale, 20.33 * scale, 5.67 * scale, 19.5 * scale, 6.5 * scale)
      ..lineTo(7 * scale, 19 * scale)
      ..lineTo(3 * scale, 20 * scale)
      ..lineTo(4 * scale, 16 * scale)
      ..close();
    canvas.drawPath(pencil, paint);
  }

  @override
  bool shouldRepaint(covariant _InvPencilPainter old) => old.color != color;
}

/// Named `GiftBoxIcon` (not `GiftIcon`) — deliberately distinct from
/// Rewards' `GiftIcon` (`screens/rewards/icons.dart`): the source itself
/// uses two DIFFERENT gift-shaped SVGs for these two contexts, not the same
/// icon twice.
class GiftBoxIcon extends StatelessWidget {
  const GiftBoxIcon({super.key, this.color = Colors.white, this.size = 19});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _GiftBoxPainter(color));
}

class _GiftBoxPainter extends CustomPainter {
  _GiftBoxPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 2, scale);
    final base = Path()
      ..moveTo(20 * scale, 12 * scale)
      ..lineTo(20 * scale, 21 * scale)
      ..lineTo(4 * scale, 21 * scale)
      ..lineTo(4 * scale, 12 * scale);
    canvas.drawPath(base, paint);
    canvas.drawRect(Rect.fromLTWH(2 * scale, 7 * scale, 20 * scale, 5 * scale), paint);
    canvas.drawLine(Offset(12 * scale, 22 * scale), Offset(12 * scale, 7 * scale), paint);
    final leftBow = Path()
      ..moveTo(12 * scale, 7 * scale)
      ..lineTo(7.5 * scale, 7 * scale)
      ..cubicTo(6.12 * scale, 7 * scale, 5 * scale, 5.88 * scale, 5 * scale, 4.5 * scale)
      ..cubicTo(5 * scale, 3.12 * scale, 6.12 * scale, 2 * scale, 7.5 * scale, 2 * scale)
      ..cubicTo(11 * scale, 2 * scale, 12 * scale, 7 * scale, 12 * scale, 7 * scale)
      ..close();
    canvas.drawPath(leftBow, paint);
    final rightBow = Path()
      ..moveTo(12 * scale, 7 * scale)
      ..lineTo(16.5 * scale, 7 * scale)
      ..cubicTo(17.88 * scale, 7 * scale, 19 * scale, 5.88 * scale, 19 * scale, 4.5 * scale)
      ..cubicTo(19 * scale, 3.12 * scale, 17.88 * scale, 2 * scale, 16.5 * scale, 2 * scale)
      ..cubicTo(13 * scale, 2 * scale, 12 * scale, 7 * scale, 12 * scale, 7 * scale)
      ..close();
    canvas.drawPath(rightBow, paint);
  }

  @override
  bool shouldRepaint(covariant _GiftBoxPainter old) => old.color != color;
}

class InvBookIcon extends StatelessWidget {
  const InvBookIcon({super.key, this.color = Colors.white, this.size = 19});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _InvBookPainter(color));
}

class _InvBookPainter extends CustomPainter {
  _InvBookPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 2, scale);
    final cover = Path()
      ..moveTo(4 * scale, 19.5 * scale)
      ..arcToPoint(Offset(6.5 * scale, 17 * scale), radius: Radius.circular(2.5 * scale), clockwise: false)
      ..lineTo(20 * scale, 17 * scale)
      ..lineTo(20 * scale, 4 * scale)
      ..lineTo(6.5 * scale, 4 * scale)
      ..arcToPoint(Offset(4 * scale, 6.5 * scale), radius: Radius.circular(2.5 * scale), clockwise: false)
      ..lineTo(4 * scale, 19.5 * scale)
      ..close();
    canvas.drawPath(cover, paint);
    canvas.drawLine(Offset(8 * scale, 8 * scale), Offset(16 * scale, 8 * scale), paint);
    canvas.drawLine(Offset(8 * scale, 12 * scale), Offset(13 * scale, 12 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant _InvBookPainter old) => old.color != color;
}

class LayersIcon extends StatelessWidget {
  const LayersIcon({super.key, this.color = Colors.white, this.size = 19});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _LayersPainter(color));
}

class _LayersPainter extends CustomPainter {
  _LayersPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 2, scale);
    final top = Path()
      ..moveTo(12 * scale, 2 * scale)
      ..lineTo(2 * scale, 7 * scale)
      ..lineTo(12 * scale, 12 * scale)
      ..lineTo(22 * scale, 7 * scale)
      ..close();
    canvas.drawPath(top, paint);
    final mid = Path()
      ..moveTo(2 * scale, 12 * scale)
      ..lineTo(12 * scale, 17 * scale)
      ..lineTo(22 * scale, 12 * scale);
    canvas.drawPath(mid, paint);
    final bottom = Path()
      ..moveTo(2 * scale, 17 * scale)
      ..lineTo(12 * scale, 22 * scale)
      ..lineTo(22 * scale, 17 * scale);
    canvas.drawPath(bottom, paint);
  }

  @override
  bool shouldRepaint(covariant _LayersPainter old) => old.color != color;
}

class CapIcon extends StatelessWidget {
  const CapIcon({super.key, this.color = Colors.white, this.size = 19});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _CapPainter(color));
}

class _CapPainter extends CustomPainter {
  _CapPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 2, scale);
    final top = Path()
      ..moveTo(22 * scale, 10 * scale)
      ..lineTo(12 * scale, 4 * scale)
      ..lineTo(2 * scale, 10 * scale)
      ..lineTo(12 * scale, 16 * scale)
      ..lineTo(22 * scale, 10 * scale)
      ..close();
    canvas.drawPath(top, paint);
    final strap = Path()
      ..moveTo(6 * scale, 12 * scale)
      ..lineTo(6 * scale, 17 * scale)
      ..cubicTo(6 * scale, 18.5 * scale, 8.7 * scale, 20 * scale, 12 * scale, 20 * scale)
      ..cubicTo(15.3 * scale, 20 * scale, 18 * scale, 18.5 * scale, 18 * scale, 17 * scale)
      ..lineTo(18 * scale, 12 * scale);
    canvas.drawPath(strap, paint);
  }

  @override
  bool shouldRepaint(covariant _CapPainter old) => old.color != color;
}

class InvTrophyIcon extends StatelessWidget {
  const InvTrophyIcon({super.key, this.color = Colors.white, this.size = 19});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _InvTrophyPainter(color));
}

class _InvTrophyPainter extends CustomPainter {
  _InvTrophyPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 2, scale);
    canvas.drawLine(Offset(8 * scale, 21 * scale), Offset(16 * scale, 21 * scale), paint);
    canvas.drawLine(Offset(12 * scale, 17 * scale), Offset(12 * scale, 21 * scale), paint);
    final cup = Path()
      ..moveTo(7 * scale, 4 * scale)
      ..lineTo(17 * scale, 4 * scale)
      ..lineTo(17 * scale, 8 * scale)
      ..arcToPoint(Offset(7 * scale, 8 * scale), radius: Radius.circular(5 * scale))
      ..lineTo(7 * scale, 4 * scale)
      ..close();
    canvas.drawPath(cup, paint);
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
  bool shouldRepaint(covariant _InvTrophyPainter old) => old.color != color;
}

class SimIcon extends StatelessWidget {
  const SimIcon({super.key, this.color = Colors.white, this.size = 19});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _SimPainter(color));
}

class _SimPainter extends CustomPainter {
  _SimPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 2, scale);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(7 * scale, 2 * scale, 10 * scale, 16 * scale), Radius.circular(2 * scale)),
      paint,
    );
    canvas.drawLine(Offset(9 * scale, 6 * scale), Offset(15 * scale, 6 * scale), paint);
    canvas.drawLine(Offset(9 * scale, 9 * scale), Offset(15 * scale, 9 * scale), paint);
    canvas.drawLine(Offset(9 * scale, 12 * scale), Offset(12 * scale, 12 * scale), paint);
  }

  @override
  bool shouldRepaint(covariant _SimPainter old) => old.color != color;
}

/// Ported as its own glyph — close to, but not identical to, the DRRM
/// service icon (a solid dot vs a stroked tick mark), matching the source's
/// own two separately-authored shield paths.
class InvShieldIcon extends StatelessWidget {
  const InvShieldIcon({super.key, this.color = Colors.white, this.size = 19});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _InvShieldPainter(color));
}

class _InvShieldPainter extends CustomPainter {
  _InvShieldPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 2, scale);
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
    canvas.drawCircle(Offset(12 * scale, 16.3 * scale), 0.1 * scale, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _InvShieldPainter old) => old.color != color;
}

class InvHeartIcon extends StatelessWidget {
  const InvHeartIcon({super.key, this.color = Colors.white, this.size = 19});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _InvHeartPainter(color));
}

class _InvHeartPainter extends CustomPainter {
  _InvHeartPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 2, scale);
    final heart = Path()
      ..moveTo(20.8 * scale, 4.6 * scale)
      ..cubicTo(19.42 * scale, 3.22 * scale, 17.18 * scale, 3.22 * scale, 15.8 * scale, 4.6 * scale)
      ..lineTo(12 * scale, 5.6 * scale)
      ..lineTo(11 * scale, 4.6 * scale)
      ..cubicTo(9.62 * scale, 3.22 * scale, 7.38 * scale, 3.22 * scale, 6 * scale, 4.6 * scale)
      ..cubicTo(4.62 * scale, 5.98 * scale, 4.62 * scale, 8.22 * scale, 6 * scale, 9.6 * scale)
      ..lineTo(7 * scale, 10.6 * scale)
      ..lineTo(12 * scale, 21 * scale)
      ..lineTo(19.8 * scale, 13.4 * scale)
      ..lineTo(20.8 * scale, 12.4 * scale)
      ..cubicTo(22.18 * scale, 11.02 * scale, 22.18 * scale, 8.78 * scale, 20.8 * scale, 7.4 * scale)
      ..close();
    canvas.drawPath(heart, paint);
  }

  @override
  bool shouldRepaint(covariant _InvHeartPainter old) => old.color != color;
}

/// The `.fb-routing` info-circle icon (~line 1573 of INDEX.HTML).
class InfoIcon extends StatelessWidget {
  const InfoIcon({super.key, required this.color, this.size = 15});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _InfoPainter(color));
}

class _InfoPainter extends CustomPainter {
  _InfoPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final paint = _stroke(color, 2.2, scale);
    canvas.drawCircle(Offset(12 * scale, 12 * scale), 9 * scale, paint);
    canvas.drawLine(Offset(12 * scale, 11 * scale), Offset(12 * scale, 16 * scale), paint);
    canvas.drawCircle(Offset(12 * scale, 7.5 * scale), 0.1 * scale, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _InfoPainter old) => old.color != color;
}

/// Maps [InventoryCategory.icon] (the fixture's `icon` key) to its glyph —
/// mirrors the source's `INV_ICON[icon]` lookup (~line 3288). `chat` reuses
/// [ChatIcon] from `screens/profile/icons.dart` (Phase 7) since that's the
/// exact same path as the source's own `INV_ICON.chat`, not a coincidental
/// shape match.
Widget invIcon(String icon, {Color color = Colors.white, double size = 19}) {
  switch (icon) {
    case 'wifi':
      return WifiIcon(color: color, size: size);
    case 'printer':
      return InvPrinterIcon(color: color, size: size);
    case 'droplet':
      return InvDropletIcon(color: color, size: size);
    case 'archive':
      return ArchiveIcon(color: color, size: size);
    case 'pencil':
      return InvPencilIcon(color: color, size: size);
    case 'gift':
      return GiftBoxIcon(color: color, size: size);
    case 'book':
      return InvBookIcon(color: color, size: size);
    case 'layers':
      return LayersIcon(color: color, size: size);
    case 'cap':
      return CapIcon(color: color, size: size);
    case 'trophy':
      return InvTrophyIcon(color: color, size: size);
    case 'sim':
      return SimIcon(color: color, size: size);
    case 'shield':
      return InvShieldIcon(color: color, size: size);
    case 'heart':
      return InvHeartIcon(color: color, size: size);
    case 'chat':
      return ChatIcon(color: color, size: size);
    default:
      return const SizedBox.shrink();
  }
}
