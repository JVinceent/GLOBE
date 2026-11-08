import 'dart:async';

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
import 'school_supplies/cart_screen.dart';
import 'school_supplies/mode_card.dart';
import 'school_supplies/selected_items_bar.dart';
import 'school_supplies/supply_item_row.dart';
import 'resource_request/submit_items.dart';

 
/// Per-mode pending quantity + committed cart, kept entirely separate so
/// switching modes never touches the other mode's in-progress state — ports
/// `ssQty = {granting:{}, borrowing:{}}` / `ssAdded = {granting:{}, borrowing:{}}`
/// (~line 2373 of INDEX.HTML).
class _ModeState {
  const _ModeState({this.qty = const {}, this.added = const {}});
 
  final Map<String, int> qty;
  final Map<String, bool> added;
 
  _ModeState copyWith({Map<String, int>? qty, Map<String, bool>? added}) =>
      _ModeState(qty: qty ?? this.qty, added: added ?? this.added);
}
 
const _emptyModeState = _ModeState();
 
/// Phase 12 — School Supplies.
///
/// Ports INDEX.HTML's `#schoolSuppliesView` (~line 1419): the
/// Granting/Borrowing mode toggle and the per-mode browsable item list,
/// via acicstance-app's `app/screens/SchoolSupplies.tsx`.
///
/// Redesigned selection flow (per request): each row now leads with a
/// checkbox (add/remove in one tap) instead of a separate icon + "Add
/// Item" pill, and the cart is no longer an always-inline card at the
/// bottom of this same scrollable list — it's a floating
/// [SelectedItemsBar] overlay (visible regardless of scroll position, only
/// once something's selected) leading to a dedicated [CartScreen] for
/// review/quantity-editing/removal, reached via "View Items".
class SchoolSuppliesScreen extends StatefulWidget {
  const SchoolSuppliesScreen({super.key, required this.onBack});
 
  final VoidCallback onBack;
 
  @override
  State<SchoolSuppliesScreen> createState() => _SchoolSuppliesScreenState();
}
 
class _SchoolSuppliesScreenState extends State<SchoolSuppliesScreen> {
  SchoolSuppliesMode _mode = SchoolSuppliesMode.granting;
  Map<SchoolSuppliesMode, _ModeState> _byMode = const {
    SchoolSuppliesMode.granting: _emptyModeState,
    SchoolSuppliesMode.borrowing: _emptyModeState,
  };
  final _searchController = TextEditingController();

  /// Loaded item lists per mode. Also a per-visit cache, so flipping
  /// between modes doesn't refetch (or flash a spinner) every time.
  final Map<SchoolSuppliesMode, List<SchoolSupplyItem>> _itemsByMode = {};

  /// Stock moves live (B4). Cached lists are marked stale BEFORE the list is
  /// told to reload, so the reload fetches fresh numbers — but the old list
  /// stays usable meanwhile (a submit mid-reload still has its items).
  final _stale = <SchoolSuppliesMode>{};
  final _reload = StreamController<void>.broadcast();
  StreamSubscription<void>? _stockSub;

  @override
  void initState() {
    super.initState();
    _stockSub = context.read<CatalogRepository>().inventoryChanges().listen((_) {
      _stale.addAll(SchoolSuppliesMode.values);
      _reload.add(null);
    });
    // TextEditingController doesn't rebuild its own listeners' owner on
    // change — this is what makes typing actually re-filter the list below.
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _stockSub?.cancel();
    _reload.close();
    _searchController.dispose();
    super.dispose();
  }
 
  List<SchoolSupplyItem> get _items => _itemsByMode[_mode] ?? const [];

  Future<List<SchoolSupplyItem>> _loadItems(SchoolSuppliesMode mode) async {
    final cached = _itemsByMode[mode];
    if (cached != null && !_stale.contains(mode)) return cached;
    final fresh = await context.read<CatalogRepository>().schoolSupplies(mode);
    _stale.remove(mode);
    return _itemsByMode[mode] = fresh;
  }
  _ModeState get _current => _byMode[_mode]!;
  String get _listLabel => _mode == SchoolSuppliesMode.granting ? 'School Supplies' : 'School Essentials';
 
  // Lazily defaults an item's pending quantity to 1 (0 if out of stock) the
  // first time it's browsed — ports `ssGetQty()` (~line 2379) as a pure read
  // instead of a memoizing side effect.
  int _getQty(String name, int avail) => _current.qty[name] ?? (avail > 0 ? 1 : 0);
 
  void _patchMode(_ModeState Function(_ModeState) patch) {
    setState(() => _byMode = {..._byMode, _mode: patch(_current)});
  }
 
  void _changeQty(String name, int avail, int delta) {
    final cur = _getQty(name, avail);
    final next = (cur + delta).clamp(1, avail == 0 ? 1 : avail);
    _patchMode((s) => s.copyWith(qty: {...s.qty, name: next}));
  }
 
  void _addItem(String name) {
    _patchMode((s) => s.copyWith(added: {...s.added, name: true}));
  }
 
  void _removeItem(String name) {
    _patchMode((s) {
      final added = {...s.added}..remove(name);
      return s.copyWith(added: added);
    });
  }
 
  /// Unified handler for the row checkbox — checking adds, unchecking
  /// removes, replacing the old separate "Add Item" tap target.
  void _setAdded(String name, bool value) => value ? _addItem(name) : _removeItem(name);
 
  Future<bool> _handleContinue() async {
    final mode = _mode;
    final state = _current;
    final n = state.added.length;
    final msg = mode == SchoolSuppliesMode.granting
        ? 'Request sent for $n item type${n == 1 ? '' : 's'} — pick up at the CICS help desk.'
        : 'Borrow request sent for $n item type${n == 1 ? '' : 's'} — you’ll be notified once it’s ready.';
    final lines = [
      for (final item in _itemsByMode[mode] ?? const <SchoolSupplyItem>[])
        if (state.added[item.name] ?? false)
          ItemRequestLine(itemId: item.id ?? item.name, name: item.name, qty: _getQty(item.name, item.avail)),
    ];
    final sent = await submitItemRequest(context, lines, successMessage: msg);
    if (sent && mounted) setState(() => _byMode = {..._byMode, mode: _emptyModeState});
    return sent;
  }
 
  void _openCart(List<SchoolSupplyItem> items, List<String> addedNames, Map<String, int> qty) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CartScreen(
          mode: _mode,
          items: items,
          addedNames: addedNames,
          qty: qty,
          onChangeQty: (name, delta) => _changeQty(name, items.firstWhere((it) => it.name == name).avail, delta),
          onRemove: _removeItem,
          onContinue: _handleContinue,
        ),
      ),
    );
  }
 
  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final current = _current;
    final addedNames = current.added.keys.toList();
    final mode = _mode;
 
    return Stack(
      children: [
        Screen(
          scroll: true,
          top: true,
          padding: EdgeInsets.only(bottom: 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ServiceHero(
                serviceId: 'schoolSupplies',
                icon: serviceIcon('schoolSupplies'),
                backButton: AppBackButton(onPressed: widget.onBack, semanticLabel: 'Back to Home'),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    Column(
                      children: [
                        ModeCard(
                          name: 'School Supplies Granting',
                          desc: 'Receive basic school supplies for your academic needs.',
                          selected: _mode == SchoolSuppliesMode.granting,
                          onPressed: () => setState(() {
                            _mode = SchoolSuppliesMode.granting;
                            _searchController.clear();
                          }),
                        ),
                        const SizedBox(height: 10),
                        ModeCard(
                          name: 'School Essentials Borrowing',
                          desc: 'Borrow useful academic essentials and return them after use.',
                          selected: _mode == SchoolSuppliesMode.borrowing,
                          onPressed: () => setState(() {
                            _mode = SchoolSuppliesMode.borrowing;
                            _searchController.clear();
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SearchField(
                      controller: _searchController,
                      hintText: 'Search ${_listLabel.toLowerCase()}',
                    ),
                    const SizedBox(height: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _listLabel.toUpperCase(),
                          style: AppFont.interBold(fontSize: 10.5, color: colors.textTertiary).copyWith(letterSpacing: 1),
                        ),
                        const SizedBox(height: 8),
                        LoadBuilder<List<SchoolSupplyItem>>(
                          key: ValueKey(mode),
                          load: () => _loadItems(mode),
                          reloadOn: _reload.stream,
                          builder: (context, items) {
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
                                  SupplyItemRow(
                                    item: item,
                                    qty: _getQty(item.name, item.avail),
                                    added: current.added[item.name] ?? false,
                                    onChangeQty: (delta) => _changeQty(item.name, item.avail, delta),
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
            onViewItems: () => _openCart(_items, addedNames, current.qty),
          ),
        ),
      ],
    );
  }
}