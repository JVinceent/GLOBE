import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Ports `.print-total-card` (~line 1409 of INDEX.HTML) — the live-updating
/// price/points summary, via acicstance-app's
/// `app/screens/printing/PrintTotalCard.tsx`. `total`/`points` are passed in
/// already computed — `updatePrintTotal()`'s formula lives in the screen,
/// the single source of truth for the calculation itself.
class PrintTotalCard extends StatelessWidget {
  const PrintTotalCard({super.key, required this.total, required this.points});

  final double total;
  final int points;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;
    final isDark = colors.mode == ThemeMode2.dark;

    return Container(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.lg, horizontal: AppSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.md),
        color: colors.blueLight.withValues(alpha: isDark ? 0.14 : 0.08),
        border: Border.all(color: colors.blueLight.withValues(alpha: isDark ? 0.35 : 0.28), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: AppFont.poppinsBold(fontSize: AppFontSize.base, color: colors.textSecondary)),
              Text(
                '₱${total.toStringAsFixed(2)}',
                style: AppFont.poppinsExtraBold(fontSize: 22, color: colors.blueLight),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(
              style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textSecondary),
              children: [
                const TextSpan(text: 'or '),
                TextSpan(text: '$points', style: AppFont.interBold(color: colors.textPrimary)),
                const TextSpan(text: ' aCICSt pts · 10 pts = ₱1'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
