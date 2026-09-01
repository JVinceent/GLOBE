import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'academic_contest/icons.dart';
import 'academic_contest/support_row.dart';
import '../data/fixtures/fixtures.dart';
import '../state/toast_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/back_button.dart';
import '../widgets/screen.dart';

/// Phase 14 — Academic Contest Support.
///
/// Ports INDEX.HTML's `#academicContestView` (~line 1495): deliberately
/// simple — a static list of what's available (`acsItems`, no quantities,
/// no cart, no tracking, per the source's own "explicitly out of scope for
/// this first pass" comment), a promo callout, and ONE request action that
/// always fires the same success toast — not a per-item action, and not
/// stateful (no "added"/quantity concept anywhere on this screen, unlike
/// Phase 12/13's item-selection flows), via acicstance-app's
/// `app/screens/AcademicContest.tsx`. Migration.md is explicit: do not
/// accidentally turn this into another inventory workflow.
///
/// Reachable two ways — Home's Services carousel and Inventory — same
/// `fromHome`-driven back navigation as every other drill-down service page
/// this migration has built (see `hygiene_screen.dart`'s doc comment for
/// the full `fromHome`/`popToTop()`-via-`context.go` rationale). The back
/// button's semantic label is the source's plain, static "Back" —
/// preserved as-is, not synthesized into "Back to Home"/"Back to
/// Inventory".
class AcademicContestScreen extends StatelessWidget {
  const AcademicContestScreen({super.key, required this.fromHome, required this.onBack, required this.onBackToHome});

  final bool fromHome;
  final VoidCallback onBack;
  final VoidCallback onBackToHome;

  void _handleBack() {
    if (fromHome) {
      onBackToHome();
    } else {
      onBack();
    }
  }

  void _handleRequest(BuildContext context) {
    context.read<ToastStore>().show(
          'Assistance request sent — the CICS Student Council will follow up.',
          ToastType.success,
        );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return Screen(
      scroll: true,
      top: true,
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.md, bottom: AppSpacing.lg),
            child: Row(
              children: [
                AppBackButton(onPressed: _handleBack),
                const SizedBox(width: 12),
                Text(
                  'Academic Contest Support',
                  style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Limited financial and promotional support for CICS students representing the college in academic competitions.',
                  style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary).copyWith(height: 1.55),
                ),
                const SizedBox(height: 16),
                Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    boxShadow: AppTheme.of(context).shadows.card,
                  ),
                  child: Column(
                    children: [
                      for (final (i, item) in acsItems.indexed)
                        SupportRow(item: item, isLast: i == acsItems.length - 1),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: colors.blueLight.withValues(alpha: 0.08),
                    border: Border.all(color: colors.blueLight.withValues(alpha: 0.18)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: SizedBox(width: 20, height: 20, child: Center(child: MegaphoneIcon(color: colors.blueLight, size: 18))),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Competitor Promotion & Recognition',
                              style: AppFont.interBold(fontSize: AppFontSize.sm, color: colors.textPrimary),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Help us support and promote CICS competitors through announcements, social media features, and recognition materials.',
                              style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textSecondary)
                                  .copyWith(height: 1.45),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppButton(label: 'Request Assistance →', onPressed: () => _handleRequest(context)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
