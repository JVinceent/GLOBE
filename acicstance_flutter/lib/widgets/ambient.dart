import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
 
/// Ports `.ambient` — soft, slowly-drifting glows behind the Auth/Onboarding
/// entry experience (INDEX.HTML ~line 140: "reserved for the
/// Auth/Onboarding entry experience only, fades out on Home"), via
/// acicstance-app's `app/components/Ambient.tsx`. Purely decorative —
/// [IgnorePointer] so it never intercepts touches.
///
/// Two large, softly-diffused glows anchored at opposite corners — a blue
/// wash top-left, a cyan wash bottom-right — both fading into white well
/// before their edges, producing a smooth diagonal gradient rather than
/// visible blob outlines.
///
/// The source draws these as solid circles + `filter:blur(60px)`. Flutter's
/// [BackdropFilter]/blur doesn't compose the same way behind sibling content
/// here either, so — matching the RN port's own reasoning — this uses
/// [RadialGradient]-filled circles (opaque center fading to transparent
/// edge, with extra stops for a smoother falloff) instead of relying on
/// blur.
///
/// Under reduced motion the source keeps the glow but stops the drift; this
/// does the same rather than hiding it.
class Ambient extends StatelessWidget {
  const Ambient({super.key});
 
  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
 
    return IgnorePointer(
      child: ClipRect(
        child: Stack(
          children: [
            // Top-left corner wash.
            Positioned(
              top: -220,
              left: -220,
              child: _Glow(
                size: 620,
                color: colors.blueMid,
                peakAlpha: 0.30,
                duration: const Duration(milliseconds: 18000),
              ),
            ),
            // Bottom-right corner wash.
            Positioned(
              bottom: -240,
              right: -200,
              child: _Glow(
                size: 640,
                color: colors.cyan,
                peakAlpha: 0.28,
                duration: const Duration(milliseconds: 22000),
                reverse: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
 
class _Glow extends StatefulWidget {
  const _Glow({
    required this.size,
    required this.color,
    required this.duration,
    this.peakAlpha = 0.3,
    this.reverse = false,
  });
 
  final double size;
  final Color color;
  final Duration duration;
  final double peakAlpha;
  final bool reverse;
 
  @override
  State<_Glow> createState() => _GlowState();
}
 
class _GlowState extends State<_Glow> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
 
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final reducedMotion = WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;
    if (!reducedMotion) {
      _controller.repeat(reverse: true);
    }
  }
 
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
 
  @override
  Widget build(BuildContext context) {
    final dx = widget.reverse ? -16.0 : 18.0;
    final dy = widget.reverse ? -12.0 : 14.0;
    final peakScale = widget.reverse ? 1.04 : 1.05;
    final curved = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
 
    return AnimatedBuilder(
      animation: curved,
      builder: (context, child) {
        final t = curved.value;
        return Transform.translate(
          offset: Offset(t * dx, t * dy),
          child: Transform.scale(scale: 1 + t * (peakScale - 1), child: child),
        );
      },
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                widget.color.withValues(alpha: widget.peakAlpha),
                widget.color.withValues(alpha: widget.peakAlpha * 0.75),
                widget.color.withValues(alpha: widget.peakAlpha * 0.32),
                widget.color.withValues(alpha: 0),
              ],
              stops: const [0, 0.35, 0.68, 1],
            ),
          ),
        ),
      ),
    );
  }
}