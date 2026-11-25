import 'package:flutter/material.dart';
import '../content/privacy_notice.dart';
import '../theme/app_theme.dart';
import '../widgets/back_button.dart';
import '../widgets/screen.dart';

/// Full Privacy Notice, opened from the Sign Up form's consent checkbox.
class PrivacyNoticeScreen extends StatelessWidget {
  const PrivacyNoticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    return Screen(
      scroll: true,
      top: true,
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.md, bottom: AppSpacing.lg),
            child: Row(
              children: [
                AppBackButton(onPressed: () => Navigator.of(context).pop(), semanticLabel: 'Back to Sign Up'),
                const SizedBox(width: 12),
                Text('Privacy Notice', style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary)),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (privacyNoticeIsDraft)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.warning.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: Text(
                      'Draft — pending review by aCICStance officers and the BatStateU Data Privacy Office.',
                      style: AppFont.interSemiBold(fontSize: AppFontSize.sm, color: colors.warning),
                    ),
                  ),
                Text(
                  'Version $privacyNoticeVersion',
                  style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textTertiary),
                ),
                for (final section in privacyNoticeSections) ...[
                  const SizedBox(height: 18),
                  Text(section.heading, style: AppFont.poppinsBold(fontSize: AppFontSize.md, color: colors.textPrimary)),
                  const SizedBox(height: 6),
                  Text(
                    section.body,
                    style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary)
                        .copyWith(height: 1.55),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
