import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

const _holdMs = 3000; // matches the source's `setTimeout(dismiss, 3000)`
const _tileInMs = 500; // matches the source's tile-in tween duration
const _exitMs = 450; // matches the source's `gsap.to(splash, {..., duration:.45})`

/// Phase 1 — App Bootstrap & Splash.
///
/// Ports INDEX.HTML's `.splash-screen`/`.splash-icon-tile` (~line 118): a
/// branded blue-gradient icon tile holding the white logo mark, shown for a
/// fixed 3s before the app hands off to Auth. Ported from acicstance-app's
/// `app/screens/Splash.tsx`, which documents the source's GSAP timeline
/// exactly:
///   - tile: opacity 0->1, scale .85->1, 500ms, ease-out (power2.out)
///   - whole screen: fades out over 450ms starting at the 3000ms mark
///     (delay:3, duration:.45, ease:'power2.in'), then the screen is
///     dismissed on completion.
/// [MediaQuery.disableAnimationsOf] mirrors the source's own
/// `prefers-reduced-motion` fast path and RN's `useReducedMotion()`: skip
/// both tweens, still hold for the same 3000ms, then hand off with no fade.
///
/// `onDone` is called once, when the hold+exit timeline finishes (or
/// immediately after the hold, under reduced motion) — the caller navigates
/// to Auth. Kept as a callback rather than baking `go_router` navigation in
/// here so this widget stays trivially golden-testable in isolation.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _tileOpacity;
  late final Animation<double> _tileScale;
  late final Animation<double> _screenOpacity;
  bool _reducedMotion = false;
  bool _done = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _holdMs + _exitMs),
    );

    _tileOpacity = CurvedAnimation(
      parent: _controller,
      curve: Interval(0, _tileInMs / (_holdMs + _exitMs), curve: Curves.easeOut),
    );
    _tileScale = Tween<double>(begin: 0.85, end: 1).animate(_tileOpacity);
    _screenOpacity = CurvedAnimation(
      parent: _controller,
      curve: Interval(_holdMs / (_holdMs + _exitMs), 1, curve: Curves.easeIn),
    ).drive(Tween<double>(begin: 1, end: 0));

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) _finish();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    _reducedMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (_reducedMotion) {
      _controller.value = _tileInMs / (_holdMs + _exitMs); // tile fully in, no screen fade
      Future.delayed(const Duration(milliseconds: _holdMs), _finish);
    } else {
      _controller.forward();
    }
  }

  void _finish() {
    if (_done) return;
    _done = true;
    widget.onDone();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final shadows = AppTheme.of(context).shadows;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _reducedMotion ? 1 : _screenOpacity.value,
          child: child,
        );
      },
      child: ColoredBox(
        color: colors.bg,
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final opacity = _reducedMotion ? 1.0 : _tileOpacity.value.clamp(0.0, 1.0);
              final scale = _reducedMotion ? 1.0 : _tileScale.value;
              return Opacity(
                opacity: opacity,
                child: Transform.scale(scale: scale, child: child),
              );
            },
            child: Container(
              width: 128,
              height: 128,
              decoration: BoxDecoration(
                // 28px, matching INDEX.HTML's .splash-icon-tile border-radius
                // exactly — not one of the shared AppRadii steps (sm/md/lg),
                // so kept as a literal rather than a misleading composition.
                borderRadius: BorderRadius.circular(28),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [colors.blueMid, colors.blueDeep],
                ),
                boxShadow: shadows.brandGlow,
              ),
              alignment: Alignment.center,
              child: Image.asset(
                'assets/brand/logo-mark-white.png',
                width: 72,
                height: 72,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
