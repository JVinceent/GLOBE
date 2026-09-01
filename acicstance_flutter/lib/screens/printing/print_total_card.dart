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

    return Container(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.lg, horizontal: AppSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.md),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.blueDeep, colors.blueMid],
        ),
        boxShadow: theme.shadows.brandGlow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: AppFont.poppinsBold(fontSize: AppFontSize.base, color: const Color(0xD9FFFFFF))),
              Text(
                '₱${total.toStringAsFixed(2)}',
                style: AppFont.poppinsExtraBold(fontSize: 22, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(
              style: AppFont.interRegular(fontSize: AppFontSize.sm, color: const Color(0xC7FFFFFF)),
              children: [
                const TextSpan(text: 'or '),
                TextSpan(text: '$points', style: AppFont.interBold(color: Colors.white)),
                const TextSpan(text: ' aCICSt pts · 10 pts = ₱1'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
