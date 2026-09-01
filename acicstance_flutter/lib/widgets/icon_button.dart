import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Ports the small circular/square icon-only buttons repeated across every
/// drill-down header and inline control in the source (`.fb-back`,
/// `.print-edit-btn`, `.pw-toggle`), via acicstance-app's
/// `app/components/IconButton.tsx`. Press feedback mirrors the source's
/// scale-down-on-press tween.
enum AppIconButtonShape { circle, tile }

class AppIconButton extends StatefulWidget {
  const AppIconButton({
    super.key,
    required this.child,
    this.onPressed,
    this.shape = AppIconButtonShape.circle,
    this.active = false,
    this.size = 34,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onPressed;

  /// circle matches `.fb-back` (drill-down back button); tile matches
  /// `.print-edit-btn` (small square icon toggle).
  final AppIconButtonShape shape;
  final bool active;
  final double size;
  final String? semanticLabel;

  @override
  State<AppIconButton> createState() => _AppIconButtonState();
}

class _AppIconButtonState extends State<AppIconButton> {
  double _scale = 1;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _scale = 0.9),
        onTapCancel: () => setState(() => _scale = 1),
        onTapUp: (_) => setState(() => _scale = 1),
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _scale,
          duration: const Duration(milliseconds: 100),
          child: Container(
            width: widget.size,
            height: widget.size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: widget.active ? theme.colors.blueLight : theme.colors.surface,
              borderRadius: BorderRadius.circular(
                widget.shape == AppIconButtonShape.circle ? widget.size / 2 : AppRadii.sm,
              ),
              boxShadow: widget.active ? null : theme.shadows.card,
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
