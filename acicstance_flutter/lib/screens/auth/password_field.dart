import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'form_field.dart';

/// Ports the source's password `.field` + `.pw-toggle`, via acicstance-app's
/// `app/screens/auth/PasswordField.tsx`. Note: the source reuses the SAME
/// open-eye icon for both the shown and hidden states (only the
/// state/label change, not the glyph) — preserved here rather than swapping
/// in an eye-off icon, which the source never does.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.label,
    required this.placeholder,
    required this.error,
    this.invalid = false,
    required this.controller,
    this.onChanged,
  });

  final String label;
  final String placeholder;
  final String error;
  final bool invalid;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return AppFormField(
      label: widget.label,
      placeholder: widget.placeholder,
      error: widget.error,
      invalid: widget.invalid,
      controller: widget.controller,
      obscureText: !_visible,
      onChanged: widget.onChanged,
      rightAccessory: GestureDetector(
        onTap: () => setState(() => _visible = !_visible),
        child: Padding(
          padding: const EdgeInsets.all(4),
          // Same glyph for both shown/hidden states, only the semantic
          // label changes — matches the source, which never swaps in an
          // eye-off icon either.
          child: Icon(
            Icons.visibility_outlined,
            size: 18,
            color: colors.textTertiary,
            semanticLabel: _visible ? 'Hide password' : 'Show password',
          ),
        ),
      ),
    );
  }
}
