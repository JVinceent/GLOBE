import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../state/toast_store.dart';
import '../theme/app_theme.dart';
import '../widgets/back_button.dart';
import '../widgets/screen.dart';
import 'inventory/icons.dart' show InvHeartIcon;
import 'inventory/item_card.dart';
import 'inventory/link_row.dart';
import 'inventory/proto_note.dart';
import 'inventory/summary_card.dart';

/// Phase 10 — Inventory Category Detail.
///
/// Ports INDEX.HTML's `openCategoryDetail()` (~line 3341): the category
/// blurb, an optional "community-donated" tag, and a body that renders
/// differently per `kind` — matching the source's own branching exactly
/// (items -> item list, application -> a single summary CTA card, slots ->
/// the same summary card plus optional "Materials on hand" and "Choose a
/// subject" sections, links -> a plain action-row list) — ending in the
/// same prototype disclaimer every inventory screen shows, via
/// acicstance-app's `app/screens/CategoryDetail.tsx`.
///
/// Reachable for ANY category by id, including the 4 the Inventory root
/// list (Phase 9) special-cases straight to their own service screens
/// (hygiene-granting/reviewer/contest/drrm) — the source's own
/// `openCategoryDetail()` doesn't special-case those ids either; the
/// special-casing lives entirely in the list row's tap handler, one level
/// up (Phase 9's `_openInventoryCategory`), so this screen stays a
/// generic, id-driven renderer exactly like the source's function is.
class CategoryDetailScreen extends StatelessWidget {
  const CategoryDetailScreen({
    super.key,
    required this.category,
    required this.onBack,
    required this.onOpenItem,
    required this.onOpenSummary,
    required this.onOpenFeedback,
  });

  final InventoryCategory category;
  final VoidCallback onBack;
  final ValueChanged<InventoryItem> onOpenItem;

  /// Called when the category has a `summary` and it's tapped — mirrors the
  /// source's `Object.assign({name:summary.title,sub:summary.sub}, summary)`
  /// (opens Item Detail looked up by the summary's own title as the item name).
  final VoidCallback onOpenSummary;
  final VoidCallback onOpenFeedback;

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
                AppBackButton(onPressed: onBack, semanticLabel: 'Back to Inventory'),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    category.name,
                    style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              // Ports the source's `<View style={{gap:16}}>` — every direct
              // child gets a uniform 16px gap, so blocks are built as a flat
              // list here and joined with SizedBox(height:16) below, rather
              // than manually tracking which conditional block preceded
              // which (Flutter's Column has no CSS gap equivalent).
              children: [
                for (final (i, block) in _blocks(context).indexed) ...[
                  if (i > 0) const SizedBox(height: 16),
                  block,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the flat list of top-level blocks this screen renders, in
  /// source order, so the caller can join them with a uniform 16px gap
  /// (mirroring `<View style={{gap:16}}>`) without hand-tracking which
  /// conditional section preceded which.
  List<Widget> _blocks(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return [
      Text(
        category.blurb,
        style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary).copyWith(height: 1.55),
      ),
      if (category.donated)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            InvHeartIcon(color: colors.textTertiary, size: 13),
            const SizedBox(width: 5),
            Text(
              'Community-donated resources',
              style: AppFont.interSemiBold(fontSize: AppFontSize.sm, color: colors.textTertiary),
            ),
          ],
        ),
      if (category.kind == InventoryKind.items && category.items != null) _itemList(category.items!),
      if (category.kind == InventoryKind.application && category.summary != null)
        SummaryCard(summary: category.summary!, onPressed: onOpenSummary),
      if (category.kind == InventoryKind.slots && category.summary != null)
        SummaryCard(summary: category.summary!, onPressed: onOpenSummary),
      if (category.kind == InventoryKind.slots && category.materials != null)
        _labeledItemList(colors, 'Materials on hand', category.materials!),
      if (category.kind == InventoryKind.slots && category.slots != null)
        _labeledItemList(colors, 'Choose a subject', category.slots!),
      if (category.kind == InventoryKind.links && category.links != null)
        Column(
          children: [
            for (final (i, link) in category.links!.indexed) ...[
              if (i > 0) const SizedBox(height: 10),
              LinkRow(
                link: link,
                onPressed: () {
                  if (link.action == InventoryLinkAction.submit) {
                    onOpenFeedback();
                  } else {
                    context.read<ToastStore>().show('${link.label} — this screen isn’t built yet.');
                  }
                },
              ),
            ],
          ],
        ),
      const Center(child: ProtoNote()),
    ];
  }

  Widget _labeledItemList(ThemeColors colors, String label, List<InventoryItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label.toUpperCase(),
          style: AppFont.interBold(fontSize: AppFontSize.sm, color: colors.textTertiary).copyWith(letterSpacing: 1),
        ),
        const SizedBox(height: 10),
        _itemList(items),
      ],
    );
  }

  Widget _itemList(List<InventoryItem> items) {
    return Column(
      children: [
        for (final (i, item) in items.indexed) ...[
          if (i > 0) const SizedBox(height: 10),
          InvItemCard(item: item, onPressed: () => onOpenItem(item)),
        ],
      ],
    );
  }
}
