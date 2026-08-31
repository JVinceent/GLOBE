import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'icons.dart';

/// Ports `.points-card` (~line 1070 of INDEX.HTML) — tapping the card OR the
/// Redeem button both just switch to the Rewards tab (source: both wired to
/// `document.getElementById('navRewards').click()`), via acicstance-app's
/// `app/screens/home/PointsCard.tsx`.
class PointsCard extends StatelessWidget {
  const PointsCard({super.key, required this.points, required this.rewardsAvailable, required this.onPressed});

  final int points;
  final int rewardsAvailable;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Semantics(
      button: true,
      label: 'View Rewards',
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(bottom: AppSpacing.lg),
          padding: EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.md),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0A6DD8), Color(0xFF1A8FE8)],
            ),
            boxShadow: theme.shadows.brandGlow,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'aCICSt Points',
                      style: AppFont.interBold(fontSize: AppFontSize.sm, color: const Color(0xC7FFFFFF))
                          .copyWith(letterSpacing: 1),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: _formatPoints(points),
                              style: AppFont.poppinsExtraBold(fontSize: AppFontSize.display, color: Colors.white),
                            ),
                            TextSpan(
                              text: ' pts',
                              style: AppFont.interSemiBold(fontSize: AppFontSize.lg, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const StarIcon(color: Color(0xFFFFD75E), size: 12),
                          const SizedBox(width: 5),
                          Text(
                            '$rewardsAvailable reward${rewardsAvailable == 1 ? '' : 's'} available',
                            style: AppFont.interBold(fontSize: AppFontSize.sm, color: const Color(0xD1FFFFFF)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0x29FFFFFF),
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  border: Border.all(color: const Color(0x4DFFFFFF)),
                ),
                child: Text('Redeem →', style: AppFont.interBold(fontSize: AppFontSize.sm, color: Colors.white)),
              ),
            ],
          ),
        ),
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
