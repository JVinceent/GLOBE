import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'faqs/faq_item.dart';
import '../data/repositories/catalog_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/back_button.dart';
import '../widgets/load_builder.dart';
import '../widgets/screen.dart';

/// Phase 15 — FAQs.
///
/// Ports INDEX.HTML's `#faqsView` (~line 1604): the intro line and the
/// independent accordion list (`faqs` — each row opens/closes on its own,
/// no single-open-at-a-time behavior), via acicstance-app's
/// `app/screens/Faqs.tsx`. Single entry point, reached only from Home's
/// Quick Access "FAQs" tile, so the back button always lands on Home
/// (`closeFaqs()` unconditionally calls `showShellView('homeView',
/// 'navHome')`) — [onBack] is wired to `context.go(AppRoutes.home)` by the
/// router, which clears the whole go_router stack, same "always land on
/// Home" semantics Phase 13/14's `fromHome:true` branch uses.
class FaqsScreen extends StatelessWidget {
  const FaqsScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return Screen(
      scroll: true,
      top: true,
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.md, bottom: AppSpacing.lg),
            child: Row(
              children: [
                AppBackButton(onPressed: onBack, semanticLabel: 'Back to Home'),
                const SizedBox(width: 12),
                Text('FAQs', style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary)),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Quick answers about aCICST Points, services, and inventory.',
                  style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary).copyWith(height: 1.55),
                ),
                const SizedBox(height: 14),
                LoadBuilder(
                  load: context.read<CatalogRepository>().faqs,
                  builder: (context, faqs) => Column(
                    children: [
                      for (final (i, faq) in faqs.indexed) ...[
                        if (i > 0) const SizedBox(height: 10),
                        FaqItem(faq: faq),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
