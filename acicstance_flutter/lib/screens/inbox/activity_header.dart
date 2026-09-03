import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Ports the reference "Activity" screen's page header — a large title
/// plus a gray descriptive subtitle, left-aligned above the Active
/// Request card.
class ActivityHeader extends StatelessWidget {
  const ActivityHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return Padding(
      padding: EdgeInsets.only(left: AppSpacing.xxl, right: AppSpacing.xxl, top: AppSpacing.sm, bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Activity',
            style: AppFont.poppinsExtraBold(fontSize: AppFontSize.displayLg, color: colors.textPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            'Track your requests and recent activity',
            style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}