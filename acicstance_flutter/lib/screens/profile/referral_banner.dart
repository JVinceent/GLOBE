import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../home/icons.dart';
import '../rewards/icons.dart';

/// Ports `#profileReferral` (`.profile-promo`, ~line 1206 of INDEX.HTML) —
/// "Refer a classmate / Earn 50 pts when they sign up.", via
/// acicstance-app's `app/screens/profile/ReferralBanner.tsx`. Same gift
/// glyph as Rewards' redeem CTA ([GiftIcon]), reused here with
/// `colors.blueLight` instead of white. Tapping it just shows a success
/// toast (~line 3093-3094 of the source) — no real referral-link/clipboard
/// integration.
class ReferralBanner extends StatefulWidget {
  const ReferralBanner({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<ReferralBanner> createState() => _ReferralBannerState();
}

class _ReferralBannerState extends State<ReferralBanner> {
  double _scale = 1;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(bottom: AppSpacing.md),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _scale = 0.98),
        onTapCancel: () => setState(() => _scale = 1),
        onTapUp: (_) => setState(() => _scale = 1),
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _scale,
          duration: const Duration(milliseconds: 100),
          child: Container(
            padding: EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.md),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [theme.colors.surface2, theme.colors.surface],
              ),
              boxShadow: theme.shadows.card,
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: theme.colors.surface3, borderRadius: BorderRadius.circular(12)),
                  child: GiftIcon(size: 20, color: theme.colors.blueLight),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Refer a classmate',
                        style: AppFont.interBold(fontSize: AppFontSize.md, color: theme.colors.textPrimary),
                      ),
                      Text(
                        'Earn 50 pts when they sign up',
                        style: AppFont.interRegular(fontSize: AppFontSize.sm, color: theme.colors.textSecondary),
                      ),
                    ],
                  ),
                ),
                ChevronRightIcon(color: theme.colors.textTertiary, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
