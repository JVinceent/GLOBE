import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_button.dart';

/// A bottom-sheet "are you sure?" for actions that can't be undone (e.g.
/// cancelling a request). Styled like the app's other sheet (SelectField).
/// Resolves true only when the user confirms.
Future<bool> showConfirmSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Keep it',
}) async {
  final colors = AppTheme.of(context).colors;
  final confirmed = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: colors.surface,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.md))),
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: AppFont.poppinsBold(fontSize: AppFontSize.md, color: colors.textPrimary)),
            SizedBox(height: AppSpacing.sm),
            Text(message, style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary)),
            SizedBox(height: AppSpacing.xl),
            AppButton(label: confirmLabel, onPressed: () => Navigator.of(sheetContext).pop(true)),
            SizedBox(height: AppSpacing.sm),
            AppButton(
              label: cancelLabel,
              variant: AppButtonVariant.secondary,
              onPressed: () => Navigator.of(sheetContext).pop(false),
            ),
          ],
        ),
      ),
    ),
  );
  return confirmed ?? false;
}
