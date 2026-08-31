import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Ports `.rw-balance` (~line 1165 of INDEX.HTML) — the "Current Balance"
/// hero card, via acicstance-app's `app/screens/rewards/BalanceCard.tsx`.
/// Same brand-gradient/glow treatment as Home's `PointsCard` (Phase 4),
/// reused conceptually rather than reinvented. [onRedeemPress] scrolls to
/// the Redeem Points card, mirroring `#redeemPointsQuickBtn`'s
/// `scrollIntoView` (~line 3092).
class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key, required this.points, required this.onRedeemPress});

  final int points;
  final VoidCallback onRedeemPress;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(bottom: AppSpacing.lg),
      padding: EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [theme.colors.blueDeep, theme.colors.blueMid],
        ),
        boxShadow: theme.shadows.brandGlow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Current Balance',
            style: AppFont.interBold(fontSize: AppFontSize.sm, color: const Color(0xB8FFFFFF))
                .copyWith(letterSpacing: AppLetterSpacing.wider),
          ),
          const SizedBox(height: 8),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: _formatPoints(points),
                  style: AppFont.poppinsExtraBold(fontSize: AppFontSize.displayLg, color: Colors.white),
                ),
                const TextSpan(text: ' '),
                TextSpan(
                  text: 'pts',
                  style: AppFont.interSemiBold(fontSize: AppFontSize.lg, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '10 pts = ₱1 · 10:1 conversion to Globe Rewards',
            style: AppFont.interRegular(fontSize: AppFontSize.base, color: const Color(0xC7FFFFFF)),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: onRedeemPress,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 13),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.pill),
                color: const Color(0x29FFFFFF),
              ),
              child: Text(
                'Redeem points',
                style: AppFont.interBold(fontSize: AppFontSize.base, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatPoints(int value) {
    final s = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buffer.write(',');
      buffer.write(s[i]);
    }
    return buffer.toString();
  }
}
