import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Ports `.toggle-switch`/`.toggle-track`/`.toggle-knob` (~line 675 of
/// INDEX.HTML) — the pill switch used for Dark Mode and (disabled/checked, a
/// static display-only stub) Push Notifications in Profile > Settings, via
/// acicstance-app's `app/components/Toggle.tsx`. `value` swaps the track to
/// the brand gradient and slides the knob from left to right, exactly the
/// source's `input:checked + .toggle-track` rule.
class AppToggle extends StatefulWidget {
  const AppToggle({
    super.key,
    required this.value,
    this.onChanged,
    this.disabled = false,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool disabled;
  final String? semanticLabel;

  @override
  State<AppToggle> createState() => _AppToggleState();
}

class _AppToggleState extends State<AppToggle> {
  bool get _interactive => !widget.disabled && widget.onChanged != null;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Semantics(
      toggled: widget.value,
      enabled: _interactive,
      label: widget.semanticLabel,
      child: GestureDetector(
        onTap: _interactive ? () => widget.onChanged!(!widget.value) : null,
        child: Opacity(
          opacity: widget.disabled ? 0.6 : 1,
          child: Container(
            width: 44,
            height: 26,
            alignment: Alignment.centerLeft,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.pill),
              color: theme.colors.surface3,
              gradient: widget.value
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [theme.colors.blueMid, theme.colors.blueDeep],
                    )
                  : null,
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 200),
              alignment: widget.value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 20,
                height: 20,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: const [BoxShadow(color: Color(0x4D000000), offset: Offset(0, 2), blurRadius: 5)],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
