import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Hero banner card at the top of Home.
///
/// Pairs the 3-tier campus-support message on the left with the CICS mascot
/// (`assets/brand/HelphieGreeting.png`) popping in to wave on the right.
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
    duration: const Duration(milliseconds: 850),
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
                padding: const EdgeInsets.fromLTRB(20, 16, 10, 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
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
                    ),
                    const SizedBox(width: 4),
                    SizedBox(
                      width: 122,
                      height: 118,
                      child: AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) {
                          final t = Motion.spring.transform(_controller.value);
                          final opacity = Curves.easeOut.transform(_controller.value).clamp(0.0, 1.0);
                          final dy = (1 - t.clamp(0.0, 1.0)) * 14;
                          final scale = 0.86 + 0.14 * t;
                          final angle = (1 - t.clamp(0.0, 1.0)) * -0.08;
                          return Stack(
                            alignment: Alignment.bottomCenter,
                            children: [
                              Positioned(
                                bottom: 2,
                                child: Container(
                                  width: 76 * opacity,
                                  height: 11,
                                  decoration: BoxDecoration(
                                    color: const Color(0x33002873),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                              ),
                              Opacity(
                                opacity: opacity,
                                child: Transform.translate(
                                  offset: Offset(0, dy),
                                  child: Transform.rotate(
                                    angle: angle,
                                    child: Transform.scale(
                                      scale: scale,
                                      alignment: Alignment.bottomCenter,
                                      child: child,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                        child: Image.asset(
                          'assets/brand/HelphieGreeting.png',
                          fit: BoxFit.contain,
                          semanticLabel: 'Helphie mascot waving hello',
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
    final haloCenter = Offset(size.width * 0.84, size.height * 0.48);
    canvas.drawCircle(
      haloCenter,
      size.height * 0.85,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0x3DFFFFFF),
            const Color(0x12FFFFFF),
            const Color(0x00FFFFFF),
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(Rect.fromCircle(center: haloCenter, radius: size.height * 0.85)),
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
