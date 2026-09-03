import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Ports the reference "Activity" screen's light-blue "You're in line"
/// panel that sits under the Active Request card.
class InLinePanel extends StatelessWidget {
  const InLinePanel({super.key, required this.aheadCount});

  final int aheadCount;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return Container(
      margin: EdgeInsets.only(left: AppSpacing.xxl, right: AppSpacing.xxl, bottom: AppSpacing.lg),
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.blueLight.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: colors.blueLight, shape: BoxShape.circle),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "You're in line",
                  style: AppFont.interBold(fontSize: AppFontSize.md, color: colors.blueLight),
                ),
                const SizedBox(height: 3),
                Text(
                  'There are $aheadCount people ahead of you. We\u2019ll update your status as your request moves forward.',
                  style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}