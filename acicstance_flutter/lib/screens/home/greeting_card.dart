import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Hero banner card at the top of Home.
///
/// Pairs the clean 3-tier campus-support message on the left with an original
/// animated Paper Plane Hub vector scene on the right (curved dashed flight
/// trail, origami paper plane, orbiting service bubbles, and sparkle accents).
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
    duration: const Duration(milliseconds: 1150),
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
              // Subtle diagonal ambient light wash behind the right illustration.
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
                      width: 118,
                      height: 112,
                      child: AnimatedBuilder(
                        animation: _controller,
                        builder: (context, _) => CustomPaint(
                          painter: _PaperPlaneHubPainter(progress: _controller.value),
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
    // Soft radial highlight behind the illustration.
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

    // Subtle diagonal light sweep along the bottom-right corner.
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

class _PaperPlaneHubPainter extends CustomPainter {
  const _PaperPlaneHubPainter({required this.progress});

  final double progress;

  static double _interval(double t, double begin, double end, Curve curve) {
    if (t <= begin) return 0;
    if (t >= end) return 1;
    return curve.transform((t - begin) / (end - begin));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 132;
    final sy = size.height / 124;
    canvas.save();
    canvas.scale(sx, sy);

    // 1. Soft concentric glow rings.
    final ringScale = _interval(progress, 0.0, 0.55, Curves.easeOutCubic);
    if (ringScale > 0) {
      canvas.drawCircle(const Offset(72, 68), 36 * ringScale, Paint()..color = const Color(0x1FFFFFFF));
      canvas.drawCircle(const Offset(72, 68), 24 * ringScale, Paint()..color = const Color(0x1FFFFFFF));
    }

    // 2. Curved dashed flight trail drawn progressively via PathMetrics.
    final trailT = _interval(progress, 0.05, 0.82, Curves.easeOutCubic);
    final trailPath = Path()
      ..moveTo(10, 98)
      ..cubicTo(30, 96, 36, 62, 62, 56)
      ..cubicTo(84, 51, 86, 28, 108, 24);

    if (trailT > 0) {
      final trailPaint = Paint()
        ..color = Color.fromRGBO(255, 255, 255, 0.78 * trailT.clamp(0.3, 1.0))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round;

      for (final metric in trailPath.computeMetrics()) {
        final maxLen = metric.length * trailT;
        const dash = 5.0;
        const gap = 5.0;
        var dist = 0.0;
        while (dist < maxLen) {
          final end = math.min(dist + dash, maxLen);
          canvas.drawPath(metric.extractPath(dist, end), trailPaint);
          dist += dash + gap;
        }
      }
    }

    // 3. Orbiting Mini Service Bubble 1 — Printer (left-lower).
    final b1 = _interval(progress, 0.28, 0.80, Motion.spring);
    if (b1 > 0) {
      canvas.save();
      canvas.translate(34, 76 + (1 - b1.clamp(0.0, 1.0)) * 8);
      canvas.scale(b1);
      canvas.drawCircle(Offset.zero, 15, Paint()..color = const Color(0x38FFFFFF));
      canvas.drawCircle(
        Offset.zero,
        15,
        Paint()
          ..color = const Color(0x99FFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(-7, -3, 14, 8), const Radius.circular(2)),
        Paint()..color = Colors.white,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(-4.5, -7, 9, 4), const Radius.circular(1)),
        Paint()..color = const Color(0xFFDBEAFE),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(-4.5, 3, 9, 4), const Radius.circular(1)),
        Paint()..color = const Color(0xFFBFDBFE),
      );
      canvas.restore();
    }

    // 4. Orbiting Mini Service Bubble 2 — Hygiene Drop (right-lower).
    final b2 = _interval(progress, 0.42, 0.92, Motion.spring);
    if (b2 > 0) {
      canvas.save();
      canvas.translate(88, 88 + (1 - b2.clamp(0.0, 1.0)) * 8);
      canvas.scale(b2);
      canvas.drawCircle(
        const Offset(0, 2),
        16,
        Paint()
          ..color = const Color(0x26003A8C)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawCircle(Offset.zero, 16, Paint()..color = Colors.white);
      final drop = Path()
        ..moveTo(0, -9)
        ..cubicTo(0, -9, 6.5, -2.2, 6.5, 2.2)
        ..arcToPoint(const Offset(-6.5, 2.2), radius: const Radius.circular(6.5))
        ..cubicTo(-6.5, -2.2, 0, -9, 0, -9)
        ..close();
      canvas.drawPath(drop, Paint()..color = const Color(0xFF0A6DD8));
      canvas.restore();
    }

    // 5. Hero Origami Paper Plane gliding smoothly into place along the trail.
    final planeT = _interval(progress, 0.08, 0.86, Curves.easeOutCubic);
    if (planeT > 0) {
      final dx = (1 - planeT) * -28;
      final dy = (1 - planeT) * 20;
      final scale = 0.72 + 0.28 * planeT;
      canvas.save();
      canvas.translate(92 + dx, 38 + dy);
      canvas.scale(scale);
      canvas.translate(-92, -38);

      final wingTop = Path()
        ..moveTo(118, 16)
        ..lineTo(66, 36)
        ..lineTo(86, 47)
        ..close();
      final wingBottom = Path()
        ..moveTo(118, 16)
        ..lineTo(86, 47)
        ..lineTo(93, 61)
        ..close();
      final fold = Path()
        ..moveTo(86, 47)
        ..lineTo(93, 61)
        ..lineTo(99, 51)
        ..close();

      canvas.drawPath(
        wingTop.shift(const Offset(0, 3)),
        Paint()
          ..color = const Color(0x26003A8C)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawPath(wingTop, Paint()..color = Colors.white);
      canvas.drawPath(wingBottom, Paint()..color = const Color(0xFFDBEAFE));
      canvas.drawPath(fold, Paint()..color = const Color(0xFF93C5FD));
      canvas.restore();
    }

    // 6. Sparkle star + floating accent dot.
    final sparkT = _interval(progress, 0.55, 1.0, Motion.spring);
    if (sparkT > 0) {
      canvas.save();
      canvas.translate(44, 33);
      canvas.scale(sparkT);
      final star = Path()
        ..moveTo(0, -7)
        ..lineTo(2, -2)
        ..lineTo(7, 0)
        ..lineTo(2, 2)
        ..lineTo(0, 7)
        ..lineTo(-2, 2)
        ..lineTo(-7, 0)
        ..lineTo(-2, -2)
        ..close();
      canvas.drawPath(star, Paint()..color = const Color(0xFFFDE047));
      canvas.restore();

      canvas.drawCircle(
        const Offset(114, 64),
        3.2 * sparkT.clamp(0.0, 1.0),
        Paint()..color = const Color(0xD9FFFFFF),
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PaperPlaneHubPainter oldDelegate) => oldDelegate.progress != progress;
}
