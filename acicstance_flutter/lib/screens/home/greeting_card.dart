import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Hero banner card at the top of Home.
///
/// Pairs the clean 3-tier campus-support message on the left with an original
/// animated vector Backpack scene on the right (CICS backpack with AC hex
/// emblem, stacked books, stationery cup with pencils, and motion sparks).
/// Respects reduced-motion settings and runs a one-shot entrance so widget and
/// golden tests settle deterministically.
class GreetingCard extends StatefulWidget {
  const GreetingCard({super.key});

  @override
  State<GreetingCard> createState() => _GreetingCardState();
}

class _GreetingCardState extends State<GreetingCard> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(bottom: AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        boxShadow: theme.shadows.brandGlow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF0066E8),
                Color(0xFF1589F5),
                Color(0xFF37B4FF),
              ],
              stops: [0.0, 0.56, 1.0],
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(painter: _HeroBackdropPainter()),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 12, 18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Need help today?',
                            style: AppFont.interSemiBold(fontSize: AppFontSize.base, color: const Color(0xEBFFFFFF)),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Your campus support,\nall in one place',
                            style: AppFont.poppinsExtraBold(fontSize: 19, color: Colors.white).copyWith(height: 1.2),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Printing, supplies, hygiene kits,\ntutoring, and more.',
                            style: AppFont.interRegular(fontSize: 12, color: const Color(0xDEFFFFFF))
                                .copyWith(height: 1.4),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    SizedBox(
                      width: 122,
                      height: 112,
                      child: AnimatedBuilder(
                        animation: _controller,
                        builder: (context, _) => CustomPaint(
                          painter: _BackpackScenePainter(progress: _controller.value),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroBackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final haloCenter = Offset(size.width * 0.84, size.height * 0.45);
    canvas.drawCircle(
      haloCenter,
      size.height * 0.82,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0x36FFFFFF),
            const Color(0x0DFFFFFF),
            const Color(0x00FFFFFF),
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(Rect.fromCircle(center: haloCenter, radius: size.height * 0.82)),
    );

    final sweep = Path()
      ..moveTo(size.width * 0.48, size.height)
      ..quadraticBezierTo(size.width * 0.68, size.height * 0.42, size.width, size.height * 0.12)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      sweep,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [Color(0x14FFFFFF), Color(0x2EFFFFFF)],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BackpackScenePainter extends CustomPainter {
  const _BackpackScenePainter({required this.progress});

  final double progress;

  static double _interval(double t, double begin, double end, Curve curve) {
    if (t <= begin) return 0;
    if (t >= end) return 1;
    return curve.transform((t - begin) / (end - begin));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 136;
    final sy = size.height / 122;
    canvas.save();
    canvas.scale(sx, sy);

    // 1. Ground shadow ellipse.
    final shadowT = _interval(progress, 0.0, 0.5, Curves.easeOutCubic);
    if (shadowT > 0) {
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(74, 108), width: 104 * shadowT, height: 14 * shadowT),
        Paint()..color = const Color(0x3D002873),
      );
    }

    // 2. Animated motion spark lines (top-left of backpack).
    final sparkT = _interval(progress, 0.45, 0.96, Motion.spring);
    if (sparkT > 0) {
      final sparkPaint = Paint()
        ..color = Color.fromRGBO(255, 255, 255, 0.94 * sparkT.clamp(0.0, 1.0))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round;

      void drawSpark(Offset a, Offset b) {
        final end = Offset.lerp(a, b, sparkT.clamp(0.0, 1.15))!;
        canvas.drawLine(a, end, sparkPaint);
      }

      drawSpark(const Offset(25, 24), const Offset(17, 16));
      drawSpark(const Offset(36, 15), const Offset(34, 5));
      drawSpark(const Offset(20, 36), const Offset(10, 35));
    }

    // 3. Stylized CICS Backpack bouncing cleanly into place.
    final bagT = _interval(progress, 0.0, 0.65, Motion.spring);
    if (bagT > 0) {
      canvas.save();
      canvas.translate(74, 102 + (1 - bagT.clamp(0.0, 1.0)) * 12);
      canvas.scale(0.84 + 0.16 * bagT);
      canvas.translate(-74, -102);

      // Top handle loop.
      final handle = Path()
        ..moveTo(67, 24)
        ..cubicTo(67, 11, 87, 11, 87, 24);
      canvas.drawPath(
        handle,
        Paint()
          ..color = const Color(0xFF0C63DD)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6.5
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawPath(
        handle,
        Paint()
          ..color = const Color(0xB362C4FF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0
          ..strokeCap = StrokeCap.round,
      );

      // Side depth wing.
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(44, 25, 66, 78), const Radius.circular(24)),
        Paint()..color = const Color(0xFF0A54C4),
      );

      // Main rounded backpack shell.
      const shellRect = Rect.fromLTWH(41, 22, 66, 80);
      final shellRRect = RRect.fromRectAndRadius(shellRect, const Radius.circular(23));
      canvas.drawRRect(
        shellRRect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF60C5FF), Color(0xFF1E88F7), Color(0xFF0B5ED7)],
            stops: [0.0, 0.55, 1.0],
          ).createShader(shellRect),
      );
      canvas.drawRRect(
        shellRRect,
        Paint()
          ..color = const Color(0x59FFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );

      // Top zip arc accent.
      final zipArc = Path()
        ..moveTo(48, 44)
        ..quadraticBezierTo(74, 34, 100, 44);
      canvas.drawPath(
        zipArc,
        Paint()
          ..color = const Color(0x59FFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round,
      );

      // Front rounded pocket.
      const pocketRect = Rect.fromLTWH(49, 54, 50, 40);
      final pocketRRect = RRect.fromRectAndRadius(pocketRect, const Radius.circular(13));
      canvas.drawRRect(
        pocketRRect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF3BA4FF), Color(0xFF0E69E2)],
          ).createShader(pocketRect),
      );
      canvas.drawRRect(
        pocketRRect,
        Paint()
          ..color = const Color(0x4DFFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );

      // Pocket zipper line & pull dot.
      canvas.drawLine(
        const Offset(57, 62),
        const Offset(91, 62),
        Paint()
          ..color = const Color(0x8CFFFFFF)
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(const Offset(88, 62), 2.2, Paint()..color = Colors.white);

      // Crisp white geometric AC hex emblem.
      canvas.save();
      canvas.translate(74, 44);
      final hex = Path()
        ..moveTo(0, -10)
        ..lineTo(9, -5)
        ..lineTo(9, 5)
        ..lineTo(0, 10)
        ..lineTo(-9, 5)
        ..lineTo(-9, -5)
        ..close();
      canvas.drawPath(
        hex,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..strokeJoin = StrokeJoin.round,
      );
      final mark = Path()
        ..moveTo(-5, 2)
        ..lineTo(0, -5)
        ..lineTo(5, 2)
        ..moveTo(-3, 0)
        ..lineTo(3, 0);
      canvas.drawPath(
        mark,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.restore();
      canvas.restore();
    }

    // 4. Stacked Books sliding in on the front-left.
    final booksT = _interval(progress, 0.22, 0.78, Curves.easeOutCubic);
    if (booksT > 0) {
      canvas.save();
      canvas.translate((1 - booksT) * -14, 0);
      // Bottom book.
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(8, 92, 54, 14), const Radius.circular(4)),
        Paint()..color = const Color(0xFF1778EB),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(12, 94.5, 46, 9), const Radius.circular(2.5)),
        Paint()..color = const Color(0xFFF0F7FF),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(8, 92, 12, 14), const Radius.circular(3.5)),
        Paint()..color = const Color(0xFF0B57C9),
      );
      // Top book (slightly offset).
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(13, 79, 50, 14), const Radius.circular(4)),
        Paint()..color = const Color(0xFF36A3FF),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(17, 81.5, 42, 9), const Radius.circular(2.5)),
        Paint()..color = Colors.white,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(13, 79, 11, 14), const Radius.circular(3.5)),
        Paint()..color = const Color(0xFF0E69E2),
      );
      canvas.restore();
    }

    // 5. White Pen Cup + Pencils sliding in on the front-right.
    final cupT = _interval(progress, 0.32, 0.88, Curves.easeOutCubic);
    if (cupT > 0) {
      canvas.save();
      canvas.translate((1 - cupT) * 12, (1 - cupT) * 6);

      // Left angled pencil.
      canvas.save();
      canvas.translate(103, 62);
      canvas.rotate(-14 * math.pi / 180);
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(0, 5, 6.5, 22), const Radius.circular(2)),
        Paint()..color = const Color(0xFF7DD3FC),
      );
      canvas.drawPath(
        Path()
          ..moveTo(0, 5)
          ..lineTo(6.5, 5)
          ..lineTo(3.25, 0)
          ..close(),
        Paint()..color = Colors.white,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(0, 23, 6.5, 4), const Radius.circular(1.5)),
        Paint()..color = const Color(0xFF0A54C4),
      );
      canvas.restore();

      // Right angled pencil.
      canvas.save();
      canvas.translate(115, 63);
      canvas.rotate(12 * math.pi / 180);
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(0, 5, 6.5, 22), const Radius.circular(2)),
        Paint()..color = const Color(0xFF38BDF8),
      );
      canvas.drawPath(
        Path()
          ..moveTo(0, 5)
          ..lineTo(6.5, 5)
          ..lineTo(3.25, 0)
          ..close(),
        Paint()..color = const Color(0xFFE0F2FE),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(0, 23, 6.5, 4), const Radius.circular(1.5)),
        Paint()..color = const Color(0xFF0B5ED7),
      );
      canvas.restore();

      // Clean white tapered cup.
      final cupPath = Path()
        ..moveTo(97, 80)
        ..lineTo(126, 80)
        ..lineTo(123, 105)
        ..cubicTo(122.7, 107.2, 120.8, 108.5, 118.5, 108.5)
        ..lineTo(104.5, 108.5)
        ..cubicTo(102.2, 108.5, 100.3, 107.2, 100, 105)
        ..close();
      canvas.drawPath(
        cupPath,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Colors.white, Color(0xFFDCEEFF)],
          ).createShader(const Rect.fromLTWH(97, 80, 29, 28.5)),
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(111.5, 80), width: 29, height: 6.4),
        Paint()..color = const Color(0xFFCFE7FF),
      );
      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BackpackScenePainter oldDelegate) => oldDelegate.progress != progress;
}
