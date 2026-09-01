import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Ports the source's `<select id="signup-program">` (no native Flutter
/// equivalent to a browser `<select>`) as a field-styled button that opens a
/// simple option-list modal sheet — same label/placeholder/error/invalid
/// contract as [AppFormField] so it drops into the same form layout. Via
/// acicstance-app's `app/screens/auth/SelectField.tsx`.
class SelectField extends StatelessWidget {
  const SelectField({
    super.key,
    required this.label,
    required this.placeholder,
    required this.error,
    this.invalid = false,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String placeholder;
  final String error;
  final bool invalid;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  Future<void> _openPicker(BuildContext context) async {
    final colors = AppTheme.of(context).colors;
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.md)),
      ),
      // Scroll-controlled + height-capped: some callers (e.g. Feedback's
      // concern-type list) use much longer option text than Auth's original
      // program picker, which can overflow a short viewport otherwise.
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(sheetContext).size.height * 0.8),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.all(AppSpacing.xl),
                    child: Text(label, style: AppFont.poppinsBold(fontSize: AppFontSize.md, color: colors.textPrimary)),
                  ),
                  for (final opt in options)
                    InkWell(
                      onTap: () => Navigator.of(sheetContext).pop(opt),
                      child: Container(
                        decoration: BoxDecoration(border: Border(top: BorderSide(color: colors.border))),
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 22),
                        child: Text(
                          opt,
                          style: opt == value
                              ? AppFont.interBold(fontSize: AppFontSize.lg, color: colors.blueLight)
                              : AppFont.interRegular(fontSize: AppFontSize.lg, color: colors.textPrimary),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (selected != null) onChanged(selected);
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AppFont.interSemiBold(fontSize: AppFontSize.sm, color: colors.textSecondary)),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: () => _openPicker(context),
          child: Container(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.lg, horizontal: AppSpacing.lg),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppRadii.sm),
              border: Border.all(color: invalid ? colors.error : Colors.transparent, width: 1.5),
              boxShadow: theme.shadows.card,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value.isEmpty ? placeholder : value,
                  style: AppFont.interMedium(fontSize: AppFontSize.lg, color: value.isEmpty ? colors.textTertiary : colors.textPrimary),
                ),
                Icon(Icons.keyboard_arrow_down, size: 18, color: colors.textSecondary),
              ],
            ),
          ),
        ),
        if (invalid) ...[
          const SizedBox(height: 4),
          Text(error, style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.error)),
        ],
      ],
    );
  }
}
