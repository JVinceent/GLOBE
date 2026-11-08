import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/repositories/catalog_repository.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/back_button.dart';
import '../widgets/load_builder.dart';
import '../widgets/screen.dart';
import 'home/icons.dart' show ChevronRightIcon;
import 'inventory/filter_chip.dart';
import 'inventory/category_dropdown.dart';
import 'inventory/icons.dart';
import 'inventory/item_card.dart';

enum _AvailabilityFilter { all, available, notAvailable }

/// One unavailable [InventoryItem], remembered alongside which
/// [InventoryCategory] it came from — needed since "Not Available" now
/// aggregates items across every category, so each row needs its own
/// category label and its own tap destination.
class _UnavailableEntry {
  const _UnavailableEntry({required this.category, required this.item});

  final InventoryCategory category;
  final InventoryItem item;
}

/// Phase 9 — Inventory Root.
///
/// "Not Available" no longer filters the CATEGORY list down to categories
/// whose own overall status is unavailable (a category like School
/// Supplies stays "Available" overall even while one specific item inside
/// it, e.g. Folder, is out of stock — so that item was invisible from this
/// screen until you drilled in). "Not Available" now instead aggregates
/// every actually-out-of-stock ITEM across every category's
/// `items`/`materials`/`slots`/`summary` — the exact same items Category
/// Detail's own "Not Available" filter surfaces, just rolled up to this
/// screen so nothing requires opening a category first. "All" and
/// "Available" are unchanged — still the category list.
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key, required this.onBack, required this.onOpenCategory, required this.onOpenItem});

  final VoidCallback onBack;

  /// Resolves a category to its destination.
  final ValueChanged<InventoryCategory> onOpenCategory;

  /// Opens a single item's own Item Detail screen directly — used only by
  /// the "Not Available" aggregated item list.
  final void Function(InventoryCategory category, InventoryItem item) onOpenItem;

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  _AvailabilityFilter _filter = _AvailabilityFilter.all;

  /// Null means "All Categories". Only meaningful while [_filter] is
  /// [_AvailabilityFilter.notAvailable]; reset whenever that view is left so
  /// switching back later starts from "All Categories" again.
  String? _selectedCategoryName;

  bool _matchesCategory(InventoryCategory category) {
    switch (_filter) {
      case _AvailabilityFilter.all:
        return true;
      case _AvailabilityFilter.available:
        return category.status.type != StatusType.unavailable;
      case _AvailabilityFilter.notAvailable:
        return category.status.type == StatusType.unavailable;
    }
  }

  /// Walks every category's `items`/`materials`/`slots` plus its single
  /// `summary` (synthesized into an [InventoryItem] the same way the
  /// router already does when opening Item Detail from a summary) and
  /// collects every one whose own status is [StatusType.unavailable].
  List<_UnavailableEntry> _collectUnavailableItems(List<InventoryCategory> all) {
    final entries = <_UnavailableEntry>[];

    for (final category in all) {
      void addAll(List<InventoryItem>? items) {
        if (items == null) return;
        for (final item in items) {
          if (item.status.type == StatusType.unavailable) {
            entries.add(_UnavailableEntry(category: category, item: item));
          }
        }
      }

      addAll(category.items);
      addAll(category.materials);
      addAll(category.slots);

      final summary = category.summary;
      if (summary != null && summary.status.type == StatusType.unavailable) {
        entries.add(
          _UnavailableEntry(
            category: category,
            item: InventoryItem(
              name: summary.title,
              sub: summary.sub,
              status: summary.status,
              action: summary.action,
              info: summary.info,
            ),
          ),
        );
      }
    }

    return entries;
  }

  /// Live inventory: created once so realtime isn't re-subscribed on every
  /// rebuild (filter taps rebuild this screen).
  late final Stream<void> _inventoryChanges = context.read<CatalogRepository>().inventoryChanges();

  @override
  Widget build(BuildContext context) {
    return LoadBuilder<List<InventoryCategory>>(
      load: context.read<CatalogRepository>().inventoryCategories,
      reloadOn: _inventoryChanges,
      loading: _frame(context, const LoadingView()),
      errorBuilder: (context, error, retry) => _frame(context, ErrorView(error: error, onRetry: retry)),
      builder: _buildLoaded,
    );
  }

  /// Header (with Back) around a loading/error body, so the student is never
  /// stuck on a screen that didn't load.
  Widget _frame(BuildContext context, Widget body) {
    final colors = AppTheme.of(context).colors;
    return Screen(
      scroll: true,
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.md, bottom: AppSpacing.lg),
            child: Row(
              children: [
                AppBackButton(onPressed: widget.onBack, semanticLabel: 'Back to Home'),
                const SizedBox(width: 12),
                Text('Inventory', style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary)),
              ],
            ),
          ),
          body,
        ],
      ),
    );
  }

  Widget _buildLoaded(BuildContext context, List<InventoryCategory> all) {
    final colors = AppTheme.of(context).colors;
    final showingItems = _filter == _AvailabilityFilter.notAvailable;
    final categories = showingItems ? const <InventoryCategory>[] : all.where(_matchesCategory).toList();
    final allUnavailableItems = showingItems ? _collectUnavailableItems(all) : const <_UnavailableEntry>[];

    // Preserves first-seen order across categories, same order the fixture
    // itself lists them in, for the dropdown's option list.
    final unavailableCategoryNames = {for (final entry in allUnavailableItems) entry.category.name}.toList();

    final unavailableItems = _selectedCategoryName == null
        ? allUnavailableItems
        : allUnavailableItems.where((e) => e.category.name == _selectedCategoryName).toList();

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
                AppBackButton(onPressed: widget.onBack, semanticLabel: 'Back to Home'),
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
                                Row(
                  children: [
                    InvFilterChip(
                      label: 'All',
                      selected: _filter == _AvailabilityFilter.all,
                      onTap: () => setState(() {
                        _filter = _AvailabilityFilter.all;
                        _selectedCategoryName = null;
                      }),
                    ),
                    const SizedBox(width: 8),
                    InvFilterChip(
                      label: 'Available',
                      selected: _filter == _AvailabilityFilter.available,
                      onTap: () => setState(() {
                        _filter = _AvailabilityFilter.available;
                        _selectedCategoryName = null;
                      }),
                    ),
                    const SizedBox(width: 8),
                    InvFilterChip(
                      label: 'Not Available',
                      selected: _filter == _AvailabilityFilter.notAvailable,
                      onTap: () => setState(() => _filter = _AvailabilityFilter.notAvailable),
                    ),
                  ],
                ),
                if (showingItems && unavailableCategoryNames.length > 1) ...[
                  const SizedBox(height: 12),
                  InvCategoryDropdown(
                    categories: unavailableCategoryNames,
                    selected: _selectedCategoryName,
                    onChanged: (name) => setState(() => _selectedCategoryName = name),
                  ),
                ],
                const SizedBox(height: 16),
                if (showingItems)
                  if (unavailableItems.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        _selectedCategoryName == null
                            ? 'Nothing is out of stock right now.'
                            : 'Nothing out of stock in $_selectedCategoryName right now.',
                        textAlign: TextAlign.center,
                        style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textTertiary),
                      ),
                    )
                  else
                    Column(
                      children: [
                        for (final (i, entry) in unavailableItems.indexed) ...[
                          if (i > 0) const SizedBox(height: 14),
                          // Only prints a section label when browsing "All Categories" and
                          // this item starts a new category group — no longer repeats the
                          // same label above every single card in a row.
                          if (_selectedCategoryName == null &&
                              (i == 0 || unavailableItems[i - 1].category.name != entry.category.name))
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Text(
                                entry.category.name.toUpperCase(),
                                style: AppFont.interBold(fontSize: AppFontSize.sm, color: colors.textTertiary)
                                    .copyWith(letterSpacing: 1),
                              ),
                            ),
                          InvItemCard(
                            item: entry.item,
                            onPressed: () => widget.onOpenItem(entry.category, entry.item),
                          ),
                        ],
                      ],
                    )
                else if (categories.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'No categories match this filter.',
                      textAlign: TextAlign.center,
                      style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textTertiary),
                    ),
                  )
                else
                  Column(
                    children: [
                      for (final (i, category) in categories.indexed) ...[
                        if (i > 0) const SizedBox(height: 10),
                        _CategoryRow(
                          category: category,
                          onPressed: () => widget.onOpenCategory(category),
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
  const _CategoryRow({required this.category, required this.onPressed});

  final InventoryCategory category;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.md),
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadii.md),
            boxShadow: theme.shadows.card,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  category.name,
                  style: AppFont.poppinsBold(fontSize: AppFontSize.md, color: colors.textPrimary),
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