import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../state/toast_store.dart';
import '../theme/app_theme.dart';
import '../widgets/back_button.dart';
import '../widgets/screen.dart';
import 'inventory/filter_chip.dart';
import 'inventory/icons.dart' show InvHeartIcon;
import 'inventory/item_card.dart';
import 'inventory/link_row.dart';
import 'inventory/proto_note.dart';
import 'inventory/summary_card.dart';

enum _ItemAvailabilityFilter { all, available, notAvailable }

/// Phase 10 — Inventory Category Detail.
///
/// Redesigned per request: when a category has its own item list(s) —
/// `items`, or `materials`/`slots` — an All/Available/Not Available filter
/// (identical chip row to Inventory root's own category-level filter,
/// [InvFilterChip]) sits above them. Previously an out-of-stock item like
/// "Folder" just sat wherever it fell in the flat list with no way to
/// separate it out; now "Not Available" surfaces every out-of-stock item
/// in this category on its own, the same way Inventory root already lets
/// students filter out-of-stock CATEGORIES. One filter applies across
/// every item list this screen renders (a category with both `materials`
/// and `slots` filters both together, since "show me what's unavailable in
/// this category" is a single, category-wide question, not a per-section
/// one).
class CategoryDetailScreen extends StatefulWidget {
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
  final VoidCallback onOpenSummary;
  final VoidCallback onOpenFeedback;

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  _ItemAvailabilityFilter _filter = _ItemAvailabilityFilter.all;

  bool _matches(InventoryItem item) {
    switch (_filter) {
      case _ItemAvailabilityFilter.all:
        return true;
      case _ItemAvailabilityFilter.available:
        return item.status.type != StatusType.unavailable;
      case _ItemAvailabilityFilter.notAvailable:
        return item.status.type == StatusType.unavailable;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final category = widget.category;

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
                AppBackButton(onPressed: widget.onBack, semanticLabel: 'Back to Inventory'),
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

  bool get _hasItemLists {
    final category = widget.category;
    return (category.kind == InventoryKind.items && category.items != null) ||
        (category.kind == InventoryKind.slots && (category.materials != null || category.slots != null));
  }

  List<Widget> _blocks(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final category = widget.category;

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
      if (_hasItemLists) _filterRow(colors),
      if (category.kind == InventoryKind.items && category.items != null) _itemList(category.items!),
      if (category.kind == InventoryKind.application && category.summary != null)
        SummaryCard(summary: category.summary!, onPressed: widget.onOpenSummary),
      if (category.kind == InventoryKind.slots && category.summary != null)
        SummaryCard(summary: category.summary!, onPressed: widget.onOpenSummary),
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
                    widget.onOpenFeedback();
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

  Widget _filterRow(ThemeColors colors) {
    return Row(
      children: [
        InvFilterChip(
          label: 'All',
          selected: _filter == _ItemAvailabilityFilter.all,
          onTap: () => setState(() => _filter = _ItemAvailabilityFilter.all),
        ),
        const SizedBox(width: 8),
        InvFilterChip(
          label: 'Available',
          selected: _filter == _ItemAvailabilityFilter.available,
          onTap: () => setState(() => _filter = _ItemAvailabilityFilter.available),
        ),
        const SizedBox(width: 8),
        InvFilterChip(
          label: 'Not Available',
          selected: _filter == _ItemAvailabilityFilter.notAvailable,
          onTap: () => setState(() => _filter = _ItemAvailabilityFilter.notAvailable),
        ),
      ],
    );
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
    final colors = AppTheme.of(context).colors;
    final filtered = items.where(_matches).toList();

    if (filtered.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          'No items match this filter.',
          textAlign: TextAlign.center,
          style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textTertiary),
        ),
      );
    }

    return Column(
      children: [
        for (final (i, item) in filtered.indexed) ...[
          if (i > 0) const SizedBox(height: 10),
          InvItemCard(item: item, onPressed: () => widget.onOpenItem(item)),
        ],
      ],
    );
  }
}