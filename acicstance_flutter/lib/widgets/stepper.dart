import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Ports `.stepper` — the quantity +/- control used by Free Printing (copies,
/// Phase 11) and, per the source's own comment, School Supplies/Hygiene
/// (per-item quantity, later phases) — via acicstance-app's
/// `app/components/Stepper.tsx`. Both bounds disable their button exactly
/// like the source's `.stepper-btn:disabled`.
class AppStepper extends StatelessWidget {
  const AppStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 99,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final atMin = value <= min;
    final atMax = value >= max;

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(AppRadii.pill)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepButton(
            label: '−',
            enabled: !atMin,
            semanticLabel: 'Decrease quantity',
            onPressed: () => onChanged((value - 1).clamp(min, max)),
          ),
          SizedBox(
            width: 20,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: AppFont.poppinsBold(fontSize: AppFontSize.lg, color: colors.textPrimary),
            ),
          ),
          _StepButton(
            label: '+',
            enabled: !atMax,
            semanticLabel: 'Increase quantity',
            onPressed: () => onChanged((value + 1).clamp(min, max)),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.label,
    required this.enabled,
    required this.semanticLabel,
    required this.onPressed,
  });

  final String label;
  final bool enabled;
  final String semanticLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7),
      child: Opacity(
        opacity: enabled ? 1 : 0.35,
        child: Semantics(
          button: true,
          label: semanticLabel,
          // Without this, the descendant Text('+'/'−') below contributes
          // its own glyph as semantics content, which merges with (and in
          // practice supersedes, for finder purposes) the label set above —
          // find.bySemanticsLabel('Increase quantity') would then find
          // nothing. AppIconButton doesn't hit this because its children
          // are Icons, which don't inject their own semantics text.
          child: ExcludeSemantics(
            child: GestureDetector(
              onTap: enabled ? onPressed : null,
              child: Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: colors.surface2, borderRadius: BorderRadius.circular(15)),
                child: Text(
                  label,
                  style: AppFont.interBold(fontSize: 17, color: colors.textPrimary).copyWith(height: 1),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
