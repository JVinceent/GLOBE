import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'icons.dart';

/// Ports `#quickAccessGrid` (~line 1085) — utility shortcuts only
/// (Inventory, Reward History, FAQs), not another services list, via
/// acicstance-app's `app/screens/home/QuickAccess.tsx`.
class QuickAccess extends StatelessWidget {
  const QuickAccess({super.key, required this.onInventory, required this.onRewardHistory, required this.onFaqs});

  final VoidCallback onInventory;
  final VoidCallback onRewardHistory;
  final VoidCallback onFaqs;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;

    final items = [
      ('inventory', 'Inventory', onInventory),
      ('rewardHistory', 'Reward History', onRewardHistory),
      ('faqs', 'FAQs', onFaqs),
    ];

    return Padding(
      padding: EdgeInsets.only(left: AppSpacing.xxl, right: AppSpacing.xxl, bottom: AppSpacing.xl),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) SizedBox(width: AppSpacing.md),
            Expanded(
              child: GestureDetector(
                onTap: items[i].$3,
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.lg, horizontal: 6),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    boxShadow: theme.shadows.card,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      quickAccessIcon(items[i].$1, colors.blueLight),
                      Padding(
                        padding: const EdgeInsets.only(top: 9),
                        child: Text(
                          items[i].$2,
                          textAlign: TextAlign.center,
                          style: AppFont.poppinsBold(fontSize: AppFontSize.sm, color: colors.textPrimary)
                              .copyWith(height: 1.25),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
