import 'package:flutter/material.dart';

/// A mount-triggered fade + slide, used to approximate `enterHome()`'s
/// staggered GSAP entrance timeline (top-strip slides down, points card and
/// quick-access/service/event cards slide up/in with a stagger, in that
/// order) without hand-copying its exact position-parameter math, via
/// acicstance-app's `app/screens/home/Reveal.tsx` — the source's own comment
/// frames it as "a small sparkle as the rewards preview settles in," i.e.
/// polish, not a load-bearing spec. Skipped entirely under reduced motion.
class Reveal extends StatefulWidget {
  const Reveal({super.key, required this.child, this.delay = 0, this.fromY = 0, this.fromX = 0});

  final Widget child;

  /// Ms before this element's own tween starts — approximates the source's
  /// GSAP timeline stagger/position offsets (`enterHome()`, ~line 3586).
  final int delay;

  /// Px the element travels FROM, settling to 0 — positive = from below/right.
  final double fromY;
  final double fromX;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curve;
  bool _reducedMotion = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
    _curve = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _reducedMotion = WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;
    if (!_reducedMotion) {
      Future.delayed(Duration(milliseconds: widget.delay), () {
        if (mounted) _controller.forward();
      });
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_reducedMotion) return widget.child;

    return AnimatedBuilder(
      animation: _curve,
      builder: (context, child) {
        final t = _curve.value;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(widget.fromX * (1 - t), widget.fromY * (1 - t)),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
