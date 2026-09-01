import 'package:flutter/material.dart';
import '../data/fixtures/inventory.dart' as inventory_fixture;
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/back_button.dart';
import '../widgets/screen.dart';
import '../widgets/status_pill.dart';
import 'home/icons.dart' show ChevronRightIcon;
import 'inventory/icons.dart';

/// Phase 9 — Inventory Root.
///
/// Ports INDEX.HTML's `#inventoryView` (~line 1563): the intro copy, the
/// "availability changes" info banner, the full category list (every entry
/// in `inventoryCategories`, Phase 0's fixture — unchanged, nothing
/// invented), and the prototype disclaimer note. Reached from Home's Quick
/// Access "Inventory" tile (Phase 4), via acicstance-app's
/// `app/screens/Inventory.tsx`.
///
/// Every row renders identically regardless of `kind` — the source's own
/// `invCatList` template doesn't branch on `kind` either; that distinction
/// only drives which layout Category Detail renders per category (Phase
/// 10). This phase only needs each row's `status` to render correctly via
/// the shared [StatusPill].
///
/// Four specific categories (`hygiene-granting`, `reviewer`, `contest`,
/// `drrm`) don't open a generic category detail at all — the source routes
/// them straight to their own existing service screens instead, the same
/// destinations Home's carousel/Services Directory reach for those
/// services, but with `fromHome: false` this time (it's not a "which button
/// did you tap" flag — it's literally what each destination's own
/// `fromHome` param controls: whether ITS OWN back button returns to Home
/// or to Inventory). Every other category opens the (still Phase-10-
/// placeholder) CategoryDetail route with its `categoryId`.
class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key, required this.onBack, required this.onOpenCategory});

  final VoidCallback onBack;

  /// Resolves a category to its destination — mirrors the source's
  /// `openCategory()` switch (hygiene-granting/reviewer/contest/drrm go to
  /// their own service screens with `fromHome: false`; everything else goes
  /// to CategoryDetail with the category's id).
  final ValueChanged<InventoryCategory> onOpenCategory;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return Screen(
      scroll: true,
      bottom: false,
      padding: EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.md, bottom: AppSpacing.lg),
            child: Row(
              children: [
                AppBackButton(onPressed: onBack, semanticLabel: 'Back to Home'),
                const SizedBox(width: 12),
                Text(
                  'Inventory',
                  style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Check available resources, services, and slots before requesting.',
                  style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary)
                      .copyWith(height: 1.55),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: colors.blueLight.withValues(alpha: 0.1),
                    border: Border.all(color: colors.blueLight.withValues(alpha: 0.22)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(padding: const EdgeInsets.only(top: 1), child: InfoIcon(color: colors.blueLight)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Availability changes as students borrow, request, and return resources. If an item '
                          'is currently unavailable, check back later for the next available stock.',
                          style: AppFont.interSemiBold(fontSize: AppFontSize.base, color: colors.blueLight)
                              .copyWith(height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Column(
                  children: [
                    for (final (i, category) in inventory_fixture.inventoryCategories.indexed) ...[
                      if (i > 0) const SizedBox(height: 10),
                      _CategoryRow(
                        category: category,
                        gradIndex: i,
                        onPressed: () => onOpenCategory(category),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Sample availability — updates in real time in the live system.',
                  textAlign: TextAlign.center,
                  style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textTertiary)
                      .copyWith(fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.category, required this.gradIndex, required this.onPressed});

  final InventoryCategory category;
  final int gradIndex;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;

    // Ports INV_GRAD (~line 3152) — 4 brand-blue gradient pairs, cycled by
    // list position rather than tied to any particular category.
    final gradients = <(Color, Color)>[
      (colors.blueMid, colors.blueDeep),
      (colors.cyan, colors.blueMid),
      (colors.blueLight, colors.blueMid),
      (colors.blueDeep, colors.cyan),
    ];
    final (g1, g2) = gradients[gradIndex % gradients.length];

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.md),
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadii.md),
            boxShadow: theme.shadows.card,
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [g1, g2]),
                ),
                child: invIcon(category.icon, size: 19),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      category.name,
                      style: AppFont.poppinsBold(fontSize: AppFontSize.md, color: colors.textPrimary),
                    ),
                    const SizedBox(height: 5),
                    StatusPill(data: category.status),
                  ],
                ),
              ),
              ChevronRightIcon(color: colors.textTertiary, size: 15),
            ],
          ),
        ),
      ),
    );
  }
}
