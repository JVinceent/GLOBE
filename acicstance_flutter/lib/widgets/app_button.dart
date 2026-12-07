import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Ports `.btn-primary` (brand gradient pill), `.btn-guest` (flat surface
/// pill), and the plain-text link buttons (`.forgot-link`, `.ob-skip`)
/// scattered through INDEX.HTML, via acicstance-app's `app/components/
/// Button.tsx`. Press feedback mirrors the source's
/// `:active{transform:scale(.97)}` tap-feedback rule.
enum AppButtonVariant { primary, secondary, text }

class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.enabled = true,
    this.loading = false,
    this.fullWidth = true,
    this.labelStyle,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool enabled;
  final bool loading;
  final bool fullWidth;
  final TextStyle? labelStyle;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  double _scale = 1;

  bool get _interactive => widget.enabled && !widget.loading && widget.onPressed != null;

  void _setPressed(bool pressed) {
    if (!_interactive) return;
    setState(() => _scale = pressed ? 0.97 : 1);
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;

    if (widget.variant == AppButtonVariant.text) {
      return GestureDetector(
        onTapDown: (_) => _setPressed(true),
        onTapCancel: () => _setPressed(false),
        onTapUp: (_) => _setPressed(false),
        onTap: _interactive ? widget.onPressed : null,
        child: AnimatedScale(
          scale: _scale,
          duration: const Duration(milliseconds: 100),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              widget.label,
              textAlign: TextAlign.center,
              style: widget.labelStyle ??
                  AppFont.interSemiBold(fontSize: AppFontSize.base, color: colors.textTertiary),
            ),
          ),
        ),
      );
    }

    final content = widget.loading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: widget.variant == AppButtonVariant.primary ? Colors.white : colors.textPrimary,
            ),
          )
        : Text(
            widget.label,
            textAlign: TextAlign.center,
            style: widget.labelStyle ??
                AppFont.interBold(
                  fontSize: AppFontSize.lg,
                  color: widget.variant == AppButtonVariant.primary ? Colors.white : colors.textPrimary,
                ),
          );

    final pill = Container(
      width: widget.fullWidth ? double.infinity : null,
      padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.sm),
        color: widget.variant == AppButtonVariant.secondary ? colors.surface : null,
        gradient: widget.variant == AppButtonVariant.primary
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colors.blueMid, colors.blueDeep],
              )
            : null,
        boxShadow: widget.variant == AppButtonVariant.primary ? theme.shadows.brandGlow : theme.shadows.card,
      ),
      child: content,
    );

    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapCancel: () => _setPressed(false),
      onTapUp: (_) => _setPressed(false),
      onTap: _interactive ? widget.onPressed : null,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        child: AnimatedOpacity(
          opacity: (widget.enabled) ? 1 : 0.6,
          duration: const Duration(milliseconds: 100),
          child: pill,
        ),
      ),
    );
  }
}
