import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/auth_store.dart';
import '../../theme/app_theme.dart';
import '../home/reveal.dart';
import 'cicstem_style.dart';

/// "Are you a tutee or a tutor?" (`assets/CICSTEM-upgrade/Ref_Choose.png`).
class TutoringRoleScreen extends StatelessWidget {
  const TutoringRoleScreen({super.key, required this.onBack, required this.onTutee, required this.onTutor});

  final VoidCallback onBack;
  final VoidCallback onTutee;
  final VoidCallback onTutor;

  @override
  Widget build(BuildContext context) {
    final fullName = context.watch<AuthStore>().currentUser?.name.trim() ?? '';
    final firstName = fullName.isEmpty ? 'there' : fullName.split(' ').first;

    // Sized from the screen, because the background is placed to match: Helphie
    // has to land on its white circle.
    final screen = MediaQuery.sizeOf(context);
    final insets = MediaQuery.paddingOf(context);
    final height = screen.height - insets.top;
    final cardArt = (height * 0.17).clamp(72.0, 160.0);
    final mascotHeight = height * 0.31;
    final bottomGap = math.max(height * 0.08, insets.bottom + AppSpacing.md);
    // The standing foot ends 3% above the bottom of the artwork.
    final feet = screen.height - bottomGap - mascotHeight * 0.03;

    return CicstemScaffold(
      background: CicstemArt.landingBackground,
      domeTop: feet - mascotHeight * 0.12,
      safeBottom: false,
      // The banner, cards and mascot stay together; very short screens scroll.
      child: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.sm, AppSpacing.xl, 0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: CicstemBackButton(onPressed: onBack),
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: AppSpacing.xs),
                        child: Text(
                          'Welcome, $firstName',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: cicstemText(18),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.xs),
                        decoration: BoxDecoration(color: CicstemColors.ink, borderRadius: BorderRadius.circular(14)),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('ARE YOU A', style: cicstemText(38, color: CicstemColors.banner)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                  child: Reveal(
                    fromY: 20,
                    child: Row(
                      children: [
                        Expanded(
                          child: _RoleCard(label: 'TUTEE', art: CicstemArt.penCup, artHeight: cardArt, onTap: onTutee),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: _RoleCard(label: 'TUTOR', art: CicstemArt.book, artHeight: cardArt, onTap: onTutor),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                Reveal(
                  delay: 140,
                  fromY: 24,
                  child: SizedBox(
                    height: mascotHeight,
                    child: Image.asset(CicstemArt.helphieChoose, excludeFromSemantics: true),
                  ),
                ),
                SizedBox(height: bottomGap),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({required this.label, required this.art, required this.artHeight, required this.onTap});

  final String label;
  final String art;
  final double artHeight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CicstemRaised(
      lip: 10,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.lg, AppSpacing.sm, AppSpacing.xxl),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, style: cicstemText(32, color: CicstemColors.ink)),
            ),
            const SizedBox(height: AppSpacing.md),
            Image.asset(art, height: artHeight, excludeFromSemantics: true),
          ],
        ),
      ),
    );
  }
}
