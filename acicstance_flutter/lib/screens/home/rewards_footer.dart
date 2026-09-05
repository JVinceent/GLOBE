import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/section_header.dart';
 
/// New addition (Home currently ends after "Check This Out" with no promo
/// banner or footer) — the "Get aCICSt Rewards!" promo banner, the page
/// footer (brand block + campus address + contact line), and a "Back to
/// Top" action that hands off to Home's own [ScrollController].
class RewardsFooter extends StatelessWidget {
  const RewardsFooter({super.key, required this.onOpenRewards, required this.onBackToTop});
 
  final VoidCallback onOpenRewards;
  final VoidCallback onBackToTop;
 
  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;
 
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Get aCICSt Rewards!'),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(bottom: AppSpacing.xl),
          child: GestureDetector(
            onTap: onOpenRewards,
            child: AspectRatio(
              // Matches the supplied banner's own 2600x1100-ish crop —
              // update this if a differently-shaped banner is swapped in.
              aspectRatio: 2.36,
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  boxShadow: theme.shadows.card,
                ),
                child: Image.asset('assets/promo/rewards-banner.jpg', fit: BoxFit.cover),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl, vertical: AppSpacing.xl),
          child: Column(
            children: [
              Text(
                'ACICSTANCE CORNER',
                textAlign: TextAlign.center,
                style: AppFont.poppinsExtraBold(fontSize: AppFontSize.base, color: colors.blueDeep)
                    .copyWith(letterSpacing: AppLetterSpacing.wide),
              ),
              const SizedBox(height: 6),
              Text(
                'College of Informatics and Computing Sciences, Batangas State '
                'University, The National Engineering University - Alangilan Campus',
                textAlign: TextAlign.center,
                style: AppFont.interRegular(fontSize: AppFontSize.xs, color: colors.textSecondary)
                    .copyWith(height: 1.4),
              ),
              const SizedBox(height: 10),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: AppFont.interRegular(fontSize: AppFontSize.xs, color: colors.textSecondary),
                  children: [
                    const TextSpan(text: 'Contact us at '),
                    TextSpan(
                      text: 'cicsscalangilan@g.batstate-u.edu.ph',
                      style: AppFont.interSemiBold(fontSize: AppFontSize.xs, color: colors.blueLight),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              GestureDetector(
                onTap: onBackToTop,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.arrow_upward, size: 20, color: colors.blueLight),
                    const SizedBox(width: 6),
                    Text('Back to Top', style: AppFont.interBold(fontSize: AppFontSize.base, color: colors.blueLight)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}