import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Ports `.ambient` — three soft, slowly-drifting glows behind the
/// Auth/Onboarding entry experience (INDEX.HTML ~line 140: "reserved for the
/// Auth/Onboarding entry experience only, fades out on Home"), via
/// acicstance-app's `app/components/Ambient.tsx`. Purely decorative —
/// [IgnorePointer] so it never intercepts touches.
///
/// The source draws these as solid circles + `filter:blur(60px)`. Flutter's
/// [BackdropFilter]/blur doesn't compose the same way behind sibling content
/// here either, so — matching the RN port's own reasoning — this uses a
/// [RadialGradient]-filled circle (opaque center fading to transparent edge)
/// instead, reproducing the same soft-glow look without relying on blur.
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
            _Blob(size: 260, top: -90, left: -70, color: colors.blueMid, duration: const Duration(milliseconds: 16000), reverse: false),
            _Blob(size: 220, bottom: 60, right: -80, color: colors.cyan, duration: const Duration(milliseconds: 20000), reverse: true),
            _Blob(size: 180, bottom: -100, left: 40, color: colors.blueDeep, duration: const Duration(milliseconds: 24000), reverse: true),
          ],
        ),
      ),
    );
  }
}

class _Blob extends StatefulWidget {
  const _Blob({
    required this.size,
    required this.color,
    required this.duration,
    required this.reverse,
    this.top,
    this.left,
    this.right,
    this.bottom,
  });

  final double size;
  final Color color;
  final Duration duration;
  final bool reverse;
  final double? top;
  final double? left;
  final double? right;
  final double? bottom;

  @override
  State<_Blob> createState() => _BlobState();
}

class _BlobState extends State<_Blob> with SingleTickerProviderStateMixin {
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
    final dx = widget.reverse ? -25.0 : 30.0;
    final dy = widget.reverse ? -15.0 : 20.0;
    final peakScale = widget.reverse ? 1.05 : 1.08;
    final curved = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

    return Positioned(
      top: widget.top,
      left: widget.left,
      right: widget.right,
      bottom: widget.bottom,
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: curved,
        builder: (context, child) {
          final t = curved.value;
          return Transform.translate(
            offset: Offset(t * dx, t * dy),
            child: Transform.scale(scale: 1 + t * (peakScale - 1), child: child),
          );
        },
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                widget.color.withValues(alpha: 0.42),
                widget.color.withValues(alpha: 0.22),
                widget.color.withValues(alpha: 0),
              ],
              stops: const [0, 0.6, 1],
            ),
          ),
        ),
      ),
    );
  }
}
