import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Ports `.drrm-emergency-btn` (~line 855 of INDEX.HTML) — the full-width
/// red CTA at the top of DRRM, rendered above everything else per the
/// source's own "action-first" framing, via acicstance-app's
/// `app/screens/drrm/EmergencyButton.tsx`. A one-off, not built on
/// [AppButton] ([AppButton] has no emergency-red variant and this is the
/// only screen that needs one).
class EmergencyButton extends StatefulWidget {
  const EmergencyButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<EmergencyButton> createState() => _EmergencyButtonState();
}

class _EmergencyButtonState extends State<EmergencyButton> {
  double _scale = 1;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;

    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.97),
      onTapCancel: () => setState(() => _scale = 1),
      onTapUp: (_) => setState(() => _scale = 1),
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.emergency,
            borderRadius: BorderRadius.circular(AppRadii.md),
            boxShadow: theme.shadows.emergencyGlow,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded, size: 18, color: Colors.white),
              const SizedBox(width: 10),
              Text(
                'GET EMERGENCY ASSISTANCE →',
                style: AppFont.poppinsExtraBold(fontSize: AppFontSize.lg, color: Colors.white).copyWith(letterSpacing: 0.3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
