import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Ports `.rw-stats` (~line 1172 of INDEX.HTML) — the 3-up Lifetime/
/// Redeemed/Completed summary row (`rewardsStats` fixture), via
/// acicstance-app's `app/screens/rewards/StatsRow.tsx`.
class StatsRow extends StatelessWidget {
  const StatsRow({super.key, required this.lifetime, required this.redeemed, required this.completed});

  final int lifetime;
  final int redeemed;
  final int completed;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final stats = [
      ('Lifetime', lifetime),
      ('Redeemed', redeemed),
      ('Completed', completed),
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(bottom: AppSpacing.lg),
      child: Row(
        children: [
          for (final (i, s) in stats.indexed) ...[
            if (i > 0) SizedBox(width: AppSpacing.md),
            Expanded(
              child: Container(
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.sm),
                decoration: BoxDecoration(
                  color: theme.colors.surface,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  boxShadow: theme.shadows.card,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _formatNumber(s.$2),
                      style: AppFont.poppinsExtraBold(fontSize: AppFontSize.lg + 1, color: theme.colors.textPrimary),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      s.$1,
                      style: AppFont.interSemiBold(fontSize: AppFontSize.xs, color: theme.colors.textTertiary)
                          .copyWith(letterSpacing: 0.6),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatNumber(int value) {
    final s = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buffer.write(',');
      buffer.write(s[i]);
    }
    return buffer.toString();
  }
}
