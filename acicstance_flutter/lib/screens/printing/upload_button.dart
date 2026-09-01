import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../home/icons.dart';

/// Ports `.print-upload` (~line 741 of INDEX.HTML) — tapping it opens the
/// device's file picker (`file_picker`, this phase's one new dependency —
/// local file selection only, matching Migration.md Phase 11's "local file
/// selection ... not backend printing"), via acicstance-app's
/// `app/screens/printing/UploadButton.tsx`.
class UploadButton extends StatelessWidget {
  const UploadButton({super.key, required this.fileName, required this.onPressed});

  final String? fileName;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final hasFile = fileName != null;

    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 26, horizontal: AppSpacing.xl),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadii.md),
          // The source distinguishes empty/filled with a dashed vs. solid
          // border (`border-style:dashed` on `.print-upload`); Flutter has
          // no built-in dashed BoxBorder, so this keeps the color swap (the
          // stronger of the two visual cues) and renders solid either way.
          border: Border.all(color: hasFile ? colors.blueLight : colors.border, width: 1.5),
        ),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              margin: const EdgeInsets.only(bottom: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [colors.blueMid, colors.blueDeep],
                ),
              ),
              alignment: Alignment.center,
              child: serviceIcon('printing'),
            ),
            const SizedBox(height: 6),
            Text(
              fileName ?? 'Tap to select a file',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFont.poppinsBold(fontSize: AppFontSize.md, color: colors.textPrimary),
            ),
            const SizedBox(height: 6),
            Text(
              'PDF, DOCX, or image · up to 20MB',
              style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textTertiary),
            ),
          ],
        ),
      ),
    );
  }
}
