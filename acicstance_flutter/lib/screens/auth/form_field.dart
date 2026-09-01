import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Ports INDEX.HTML's `.field` — a labeled text input with a
/// submit-triggered (not live) validation error, reused by every Auth text
/// field. Via acicstance-app's `app/screens/auth/FormField.tsx`.
class AppFormField extends StatelessWidget {
  const AppFormField({
    super.key,
    required this.label,
    this.placeholder,
    this.error,
    this.invalid = false,
    this.rightAccessory,
    this.controller,
    this.obscureText = false,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
    this.onChanged,
    this.minLines,
    this.maxLines = 1,
  });

  final String label;
  final String? placeholder;
  final String? error;

  /// True once the field has failed validation on submit — ports `.field.invalid`.
  final bool invalid;

  /// Content rendered inside the input's right edge (used by PasswordField's eye toggle).
  final Widget? rightAccessory;
  final TextEditingController? controller;
  final bool obscureText;
  final TextCapitalization textCapitalization;
  final bool autocorrect;
  final ValueChanged<String>? onChanged;

  /// For a `<textarea>`-equivalent field (e.g. Feedback's concern
  /// description, ports `<textarea rows="5">`) — leave both at their
  /// single-line defaults for a plain `<input>`-equivalent field.
  final int? minLines;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final shadows = AppTheme.of(context).shadows;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AppFont.interSemiBold(fontSize: AppFontSize.sm, color: colors.textSecondary)),
        const SizedBox(height: 6),
        Stack(
          alignment: Alignment.centerRight,
          children: [
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppRadii.sm),
                border: Border.all(color: invalid ? colors.error : Colors.transparent, width: 1.5),
                boxShadow: shadows.card,
              ),
              child: TextField(
                controller: controller,
                obscureText: obscureText,
                textCapitalization: textCapitalization,
                autocorrect: autocorrect,
                onChanged: onChanged,
                minLines: minLines,
                maxLines: maxLines,
                style: AppFont.interMedium(fontSize: AppFontSize.lg, color: colors.textPrimary),
                decoration: InputDecoration(
                  hintText: placeholder,
                  hintStyle: AppFont.interMedium(fontSize: AppFontSize.lg, color: colors.textTertiary),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.only(
                    top: AppSpacing.lg,
                    bottom: AppSpacing.lg,
                    left: AppSpacing.lg,
                    right: rightAccessory != null ? 44 : AppSpacing.lg,
                  ),
                ),
              ),
            ),
            if (rightAccessory != null) Padding(padding: const EdgeInsets.only(right: 12), child: rightAccessory),
          ],
        ),
        if (invalid && error != null) ...[
          const SizedBox(height: 4),
          Text(error!, style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.error)),
        ],
      ],
    );
  }
}
