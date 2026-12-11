import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/repositories/catalog_repository.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/back_button.dart';
import '../widgets/load_builder.dart';
import '../widgets/screen.dart';
import '../widgets/search_field.dart';
import '../widgets/service_hero.dart';
import 'home/icons.dart';
import 'hygiene/cart_screen.dart';
import 'hygiene/item_row.dart';
import 'resource_request/resource_request_controller.dart';
import 'resource_request/submit_items.dart';
import 'school_supplies/selected_items_bar.dart';

/// Phase 13 — Hygiene Essentials Granting.
///
/// Redesigned to match School Supplies' selection flow exactly: each row
/// leads with a checkbox instead of an icon + "Add Item" pill, and the
/// cart is a floating [SelectedItemsBar] overlay leading to a dedicated
/// [HygieneCartScreen], reached via "View Items". State logic is unchanged
/// — still the shared [ResourceRequestController].
class HygieneScreen extends StatefulWidget {
  const HygieneScreen({super.key, required this.fromHome, required this.onBack, required this.onBackToHome});

  final bool fromHome;
  final VoidCallback onBack;
  final VoidCallback onBackToHome;

  @override
  State<HygieneScreen> createState() => _HygieneScreenState();
}

class _HygieneScreenState extends State<HygieneScreen> {
  final _controller = ResourceRequestController();
  final _searchController = TextEditingController();

  /// Last loaded item list — the cart needs it for availability. Only read
  /// after something is selected, which implies the list has loaded.
  List<ResourceItem> _items = const [];

  /// Stock moves live (B4): the list reloads quietly when it changes.
  late final Stream<void> _stockChanges = context.read<CatalogRepository>().inventoryChanges();

  @override
  void initState() {
    super.initState();
    // TextEditingController doesn't rebuild its own listeners' owner on
    // change — this is what makes typing actually re-filter the list below.
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (widget.fromHome) {
      widget.onBackToHome();
    } else {
      widget.onBack();
    }
  }

  Future<bool> _handleContinue() async {
    final n = _controller.addedNames.length;
    final sent = await submitItemRequest(
      context,
      _controller.linesFor(_items),
      successMessage: '$n item type${n == 1 ? '' : 's'}. Pick up your items at the CICSSC Office.',
    );
    if (sent && mounted) _controller.reset();
    return sent;
  }

  void _setAdded(String name, bool value) {
    if (value) {
      _controller.addItem(name);
    } else {
      _controller.removeItem(name);
    }
  }

  void _openCart() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => HygieneCartScreen(
          items: _items,
          addedNames: _controller.addedNames,
          qty: _controller.qty,
          onChangeQty: (name, delta) =>
              _controller.changeCartQty(name, _items.firstWhere((it) => it.name == name).avail, delta),
          onRemove: _controller.removeItem,
          onContinue: _handleContinue,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final addedNames = _controller.addedNames;

        return Stack(
          children: [
            Screen(
              scroll: true,
              top: false,
              padding: const EdgeInsets.only(bottom: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ServiceHero(
                    serviceId: 'hygiene',
                    icon: serviceIcon('hygiene'),
                    backButton: AppBackButton(onPressed: _handleBack, semanticLabel: 'Back to Inventory'),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SearchField(controller: _searchController, hintText: 'Search hygiene essentials'),
                        const SizedBox(height: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'HYGIENE ESSENTIALS',
                              style: AppFont.interBold(fontSize: 10.5, color: colors.textTertiary)
                                  .copyWith(letterSpacing: 1),
                            ),
                            const SizedBox(height: 8),
                            LoadBuilder<List<ResourceItem>>(
                              load: context.read<CatalogRepository>().hygieneItems,
                              reloadOn: _stockChanges,
                              builder: (context, items) {
                                _items = items;
                                final query = _searchController.text.trim().toLowerCase();
                                final filteredItems = query.isEmpty
                                    ? items
                                    : items.where((it) => it.name.toLowerCase().contains(query)).toList();
                                if (filteredItems.isEmpty) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 24),
                                    child: Text(
                                      'No items match “${_searchController.text.trim()}”.',
                                      textAlign: TextAlign.center,
                                      style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textTertiary),
                                    ),
                                  );
                                }
                                return Container(
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(
                                  color: colors.surface,
                                  borderRadius: BorderRadius.circular(AppRadii.md),
                                  boxShadow: AppTheme.of(context).shadows.card,
                                ),
                                child: Column(
                                  children: [
                                    for (final (i, item) in filteredItems.indexed)
                                      HygieneItemRow(
                                        item: item,
                                        qty: _controller.getQty(item.name, item.avail),
                                        added: _controller.added[item.name] ?? false,
                                        onChangeQty: (delta) =>
                                            _controller.changeBrowseQty(item.name, item.avail, delta),
                                        onToggleAdded: (v) => _setAdded(item.name, v),
                                        isLast: i == filteredItems.length - 1,
                                      ),
                                  ],
                                ),
                              );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SelectedItemsBar(
                count: addedNames.length,
                onViewItems: _openCart,
              ),
            ),
          ],
        );
      },
    );
  }
}
