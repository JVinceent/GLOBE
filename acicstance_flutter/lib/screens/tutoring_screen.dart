import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'home/reveal.dart';
import 'tutoring/cicstem_style.dart';

/// Landing page of Student-to-Student Tutoring, styled for its partner event,
/// CICSTEM Upgrade (`assets/CICSTEM-upgrade/RefLanding.png`). The prototype has
/// no view for this service.
///
/// Flow: this screen → "Are you a tutee or tutor?" → the tutee course list.
class TutoringScreen extends StatelessWidget {
  const TutoringScreen({super.key, required this.onBack, required this.onContinue});

  final VoidCallback onBack;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return CicstemScaffold(
      background: CicstemArt.landingBackground,
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(left: AppSpacing.md, child: CicstemBackButton(onPressed: onBack)),
                Image.asset(CicstemArt.acicMark, height: 38, excludeFromSemantics: true),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Reveal(
            fromY: -16,
            child: FractionallySizedBox(
              widthFactor: 0.8,
              child: Image.asset(CicstemArt.logo, semanticLabel: 'CICSTEM Upgrade'),
            ),
          ),
          Expanded(
            child: Reveal(
              delay: 120,
              fromY: 24,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                child: SizedBox.expand(child: Image.asset(CicstemArt.helphieLanding, excludeFromSemantics: true)),
              ),
            ),
          ),
          Reveal(
            delay: 240,
            fromY: 16,
            child: SizedBox(
              width: 212,
              child: CicstemRaised(
                radius: 28,
                onTap: onContinue,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Text(
                    'continue',
                    textAlign: TextAlign.center,
                    style: cicstemText(26, color: CicstemColors.sky, weight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 56),
        ],
      ),
    );
  }
}
