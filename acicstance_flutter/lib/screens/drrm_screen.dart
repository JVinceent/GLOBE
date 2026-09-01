import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'drrm/emergency_button.dart';
import 'drrm/quick_action_grid.dart';
import 'drrm/resource_chip_grid.dart';
import '../data/fixtures/fixtures.dart';
import '../models/models.dart';
import '../state/toast_store.dart';
import '../theme/app_theme.dart';
import '../widgets/back_button.dart';
import '../widgets/screen.dart';

/// Phase 14 — DRRM-Related Assistance.
///
/// Ports INDEX.HTML's `#drrmView` (~line 1519): "action-first" per the
/// source's own comment — the emergency button and immediate-assistance
/// notice render above everything else, Quick Actions come next, and the
/// resource grid is a plain, non-interactive reference list kept
/// deliberately last, via acicstance-app's `app/screens/Drrm.tsx`. The
/// emergency button and all three Quick Actions are explicit prototype
/// stubs (a toast reading "... — this screen isn't built yet.") —
/// Migration.md is explicit: do not invent destination screens for any of
/// them.
///
/// Reachable two ways — Home's Services carousel and Inventory — same
/// `fromHome`-driven back navigation as Academic Contest Support and every
/// other drill-down service page this migration has built (see
/// `hygiene_screen.dart`'s doc comment for the full rationale). The back
/// button's semantic label is the source's plain, static "Back".
class DrrmScreen extends StatelessWidget {
  const DrrmScreen({super.key, required this.fromHome, required this.onBack, required this.onBackToHome});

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

  void _handleEmergency(BuildContext context) {
    context.read<ToastStore>().show(
          'Connecting you to the ACICStance Corner emergency support team — this screen isn’t built yet.',
          ToastType.error,
        );
  }

  void _handleQuickAction(BuildContext context, QuickActionItem item) {
    context.read<ToastStore>().show('${item.label} — this screen isn’t built yet.');
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;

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
                  'DRRM-Related Assistance',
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
                for (final (i, block) in <Widget>[
                  Text(
                    'Emergency support and resources for disaster preparedness and response.',
                    style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary).copyWith(height: 1.55),
                  ),
                  EmergencyButton(onPressed: () => _handleEmergency(context)),
                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: colors.emergency.withValues(alpha: 0.10),
                      border: Border.all(color: colors.emergency.withValues(alpha: 0.25)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: Center(child: Icon(Icons.error_outline, size: 18, color: colors.emergency)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Need immediate assistance?',
                                style: AppFont.interBold(fontSize: AppFontSize.md, color: colors.textPrimary),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Contact the ACICStance Corner emergency support team or proceed to the designated emergency area.',
                                style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textSecondary)
                                    .copyWith(height: 1.45),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'QUICK ACTIONS',
                        style: AppFont.interBold(fontSize: 10.5, color: colors.textTertiary).copyWith(letterSpacing: 1),
                      ),
                      SizedBox(height: AppSpacing.sm),
                      QuickActionGrid(
                        items: drrmQuickActionsData,
                        onPressed: (item) => _handleQuickAction(context, item),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AVAILABLE EMERGENCY RESOURCES',
                        style: AppFont.interBold(fontSize: 10.5, color: colors.textTertiary).copyWith(letterSpacing: 1),
                      ),
                      SizedBox(height: AppSpacing.sm),
                      ResourceChipGrid(items: drrmResources),
                    ],
                  ),
                ].indexed) ...[
                  if (i > 0) SizedBox(height: AppSpacing.lg),
                  block,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
