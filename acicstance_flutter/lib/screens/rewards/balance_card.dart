import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../home/greeting_card.dart' show HeroBackdropPainter;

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
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: const [Color(0xFF0066E8), Color(0xFF1589F5), Color(0xFF37B4FF)],
          stops: const [0.0, 0.56, 1.0],
        ),
        boxShadow: theme.shadows.brandGlow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: HeroBackdropPainter())),
          Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'aCICSt Points',
                        style: AppFont.interSemiBold(fontSize: AppFontSize.md, color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${_formatPoints(points)} pts',
                                style: AppFont.poppinsExtraBold(fontSize: 40, color: Colors.white),
                              ),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.only(left: 4, top: 4),
                            child: Text('✦', style: TextStyle(fontSize: 14, color: Colors.white)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: onRedeemPress,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                            color: const Color(0x29FFFFFF),
                            border: Border.all(color: const Color(0x4DFFFFFF)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Redeem Now',
                                style: AppFont.interSemiBold(fontSize: AppFontSize.base, color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Image.asset(
                  'assets/mascot/helphie-reading.png',
                  height: 150,
                  fit: BoxFit.contain,
                  semanticLabel: 'Helphie mascot reading',
                ),
              ],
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
