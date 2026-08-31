import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';

/// Ports the "How to Earn" `.rw-card` (~line 1187 of INDEX.HTML) — a static
/// list of [rules], via acicstance-app's `app/screens/rewards/EarnCard.tsx`.
/// No interaction (unlike the redeem tiles, these rows aren't buttons in the
/// source).
class EarnCard extends StatelessWidget {
  const EarnCard({super.key, required this.rules});

  final List<EarnRule> rules;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(bottom: AppSpacing.lg),
      padding: EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: theme.colors.surface,
        borderRadius: BorderRadius.circular(AppRadii.md),
        boxShadow: theme.shadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'How to Earn',
            style: AppFont.poppinsExtraBold(fontSize: AppFontSize.md + 2, color: theme.colors.textPrimary),
          ),
          const SizedBox(height: 14),
          for (final (i, rule) in rules.indexed) ...[
            if (i > 0) SizedBox(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(color: theme.colors.blueLight, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          rule.name,
                          style: AppFont.interMedium(fontSize: AppFontSize.base, color: theme.colors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  rule.pts,
                  style: AppFont.interBold(fontSize: AppFontSize.sm, color: theme.colors.success),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
