/// Pieces shared by the Tutee and Tutor list screens.
library;

import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'cicstem_style.dart';

/// Role name and a line of copy, with Helphie standing to the right.
class CicstemHeading extends StatelessWidget {
  const CicstemHeading({super.key, required this.title, required this.message, required this.art});

  final String title;
  final String message;
  final String art;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          flex: 8,
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: cicstemText(40)),
                const SizedBox(height: AppSpacing.sm),
                Text(message, style: cicstemText(16, weight: FontWeight.w800)),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(flex: 5, child: Image.asset(art, excludeFromSemantics: true)),
      ],
    );
  }
}

/// The small event logo that closes each list.
class CicstemFooterLogo extends StatelessWidget {
  const CicstemFooterLogo({super.key});

  @override
  Widget build(BuildContext context) {
    // Sized by height: a width-only image reports a far taller intrinsic size,
    // which would push the logo off screen.
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
      child: SizedBox(height: 38, child: Image.asset(CicstemArt.logo, semanticLabel: 'CICSTEM Upgrade')),
    );
  }
}
