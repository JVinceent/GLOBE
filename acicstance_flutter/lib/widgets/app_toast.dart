import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/toast_store.dart';
import '../theme/app_theme.dart';

/// Ports `.toast`/`.toast-pill` — a centered, frosted-material system pill
/// anchored near the top of the screen (not an edge-to-edge snackbar), via
/// acicstance-app's `app/components/Toast.tsx`. Mount ONCE near the app
/// root; every screen triggers it via `ToastStore.show()`, mirroring the
/// source's single shared `showToast()` function.
///
/// Timing matches the source's GSAP tween: quick overshoot-in (~320ms), a
/// 1.5s hold, then a faster fade-out (~220ms) — "exit faster than enter".
class AppToast extends StatefulWidget {
  const AppToast({super.key});

  @override
  State<AppToast> createState() => _AppToastState();
}

class _AppToastState extends State<AppToast> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _scale;
  int? _lastToken;

  static const _inMs = 320;
  static const _holdMs = 1500;
  static const _outMs = 220;
  static const _totalMs = _inMs + _holdMs + _outMs;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: _totalMs));
    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 0, end: 1).chain(CurveTween(curve: Curves.easeOutBack)), weight: _inMs.toDouble()),
      TweenSequenceItem(tween: ConstantTween<double>(1), weight: _holdMs.toDouble()),
      TweenSequenceItem(tween: Tween<double>(begin: 1, end: 0).chain(CurveTween(curve: Curves.easeIn)), weight: _outMs.toDouble()),
    ]).animate(_controller);
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 0.9, end: 1).chain(CurveTween(curve: Curves.easeOutBack)), weight: _inMs.toDouble()),
      TweenSequenceItem(tween: ConstantTween<double>(1), weight: _holdMs.toDouble()),
      TweenSequenceItem(tween: Tween<double>(begin: 1, end: 0.95).chain(CurveTween(curve: Curves.easeIn)), weight: _outMs.toDouble()),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final toastState = context.watch<ToastStore>().state;
    if (toastState.message != null && toastState.token != _lastToken) {
      _lastToken = toastState.token;
      _controller.forward(from: 0);
    }

    final theme = AppTheme.of(context);
    final colors = theme.colors;
    final message = toastState.message;

    return IgnorePointer(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 52),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              if (message == null || _opacity.value <= 0) return const SizedBox.shrink();
              return Opacity(
                opacity: _opacity.value.clamp(0.0, 1.0),
                child: Transform.scale(scale: _scale.value, child: child),
              );
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.85),
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                  decoration: BoxDecoration(
                    color: colors.materialBg,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: colors.materialBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check, size: 15, color: _iconColor(toastState.type, colors)),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          message ?? '',
                          style: AppFont.interSemiBold(fontSize: AppFontSize.base, color: colors.textPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _iconColor(ToastType type, ThemeColors colors) {
    switch (type) {
      case ToastType.error:
        return colors.error;
      case ToastType.success:
        return colors.success;
      case ToastType.normal:
        return colors.textPrimary;
    }
  }
}
