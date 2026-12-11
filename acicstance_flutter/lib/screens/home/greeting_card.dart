import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Hero banner card at the top of Home.
///
/// Pairs the 3-tier campus-support message on the left with the CICS mascot
/// (`assets/brand/HelphieGreeting.png`) popping in to wave on the right.
/// Respects reduced-motion settings and runs a one-shot entrance so widget and
/// golden tests settle deterministically.
class GreetingCard extends StatefulWidget {
  const GreetingCard({
    super.key,
    this.eyebrow = 'Need help today?',
    this.headline = 'Your campus support,\nall in one place',
    this.body = 'Access essential supplies and student support to help you through your day.',
    this.mascotAsset = 'assets/brand/HelphieGreeting.png',
    this.mascotLabel = 'Helphie mascot waving hello',
    this.margin,
    this.mascotRightInset = 0,
    this.eyebrowAsChip = false,
    this.mascotDownShift = 0,
    this.showMascotShadow = true,
  });

  /// Copy and mascot are overridable so other screens (e.g. the Globe Student
  /// Program page) can reuse this exact card design.
  final String eyebrow;
  final String headline;
  final String body;
  final String mascotAsset;
  final String mascotLabel;
  final EdgeInsetsGeometry? margin;

  /// Extra space to the right of the mascot, to nudge it away from the edge.
  final double mascotRightInset;

  /// Shows [eyebrow] as a highlighted pill instead of plain text.
  final bool eyebrowAsChip;

  /// Pushes the mascot down so a tall pose doesn't touch the card's top edge.
  final double mascotDownShift;

  /// The soft pill under the mascot's feet.
  final bool showMascotShadow;

  @override
  State<GreetingCard> createState() => _GreetingCardState();
}

class _GreetingCardState extends State<GreetingCard>
    with SingleTickerProviderStateMixin {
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
      margin:
          widget.margin ??
          EdgeInsets.symmetric(horizontal: AppSpacing.xxl)
              .copyWith(bottom: AppSpacing.lg),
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
              colors: [Color(0xFF0066E8), Color(0xFF1589F5), Color(0xFF37B4FF)],
              stops: [0.0, 0.56, 1.0],
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(painter: HeroBackdropPainter()),
              ),
              Padding(
                // Extra top/bottom room makes the card taller and leaves space for the larger mascot.
                padding: const EdgeInsets.fromLTRB(20, 26, 10, 20),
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
                            if (widget.eyebrowAsChip)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(
                                    AppRadii.pill,
                                  ),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.45),
                                  ),
                                ),
                                child: Text(
                                  widget.eyebrow,
                                  style: AppFont.interBold(
                                    fontSize: 11,
                                    color: Colors.white,
                                  ).copyWith(letterSpacing: 0.4),
                                ),
                              )
                            else
                              Text(
                                widget.eyebrow,
                                style: AppFont.interSemiBold(
                                  fontSize: AppFontSize.base,
                                  color: const Color(0xEBFFFFFF),
                                ),
                              ),
                            SizedBox(height: widget.eyebrowAsChip ? 10 : 6),
                            Text(
                              widget.headline,
                              style: AppFont.poppinsExtraBold(
                                fontSize: 19,
                                color: Colors.white,
                              ).copyWith(height: 1.2),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.body,
                              style: AppFont.interRegular(
                                fontSize: 12,
                                color: const Color(0xDEFFFFFF),
                              ).copyWith(height: 1.4),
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
                          final opacity = Curves.easeOut
                              .transform(_controller.value)
                              .clamp(0.0, 1.0);
                          final dy =
                              (1 - t.clamp(0.0, 1.0)) * 14 +
                              widget.mascotDownShift;
                          // Drawn 17% larger without widening the slot, so the text column keeps its width.
                          final scale = (0.86 + 0.14 * t) * 1.17;
                          final angle = (1 - t.clamp(0.0, 1.0)) * -0.08;
                          return Stack(
                            alignment: Alignment.bottomCenter,
                            children: [
                              if (widget.showMascotShadow)
                              Positioned(
                                bottom: 2,
                                child: Container(
                                  width: 89 * opacity,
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
                          widget.mascotAsset,
                          fit: BoxFit.contain,
                          semanticLabel: widget.mascotLabel,
                        ),
                      ),
                    ),
                    SizedBox(width: widget.mascotRightInset),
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

class HeroBackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final haloCenter = Offset(size.width * 0.84, size.height * 0.48);
    canvas.drawCircle(
      haloCenter,
      size.height * 0.85,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                const Color(0x3DFFFFFF),
                const Color(0x12FFFFFF),
                const Color(0x00FFFFFF),
              ],
              stops: const [0.0, 0.55, 1.0],
            ).createShader(
              Rect.fromCircle(center: haloCenter, radius: size.height * 0.85),
            ),
    );

    final sweep = Path()
      ..moveTo(size.width * 0.48, size.height)
      ..quadraticBezierTo(
        size.width * 0.68,
        size.height * 0.42,
        size.width,
        size.height * 0.12,
      )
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
