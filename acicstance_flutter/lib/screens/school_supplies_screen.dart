import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/fixtures/fixtures.dart';
import '../models/models.dart';
import '../state/toast_store.dart';
import '../theme/app_theme.dart';
import '../widgets/back_button.dart';
import '../widgets/screen.dart';
import 'school_supplies/icons.dart';
import 'school_supplies/mode_card.dart';
import 'school_supplies/selected_items_card.dart';
import 'school_supplies/supply_item_row.dart';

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
/// Ports INDEX.HTML's `#schoolSuppliesView` (~line 1419) end to end: the
/// Granting/Borrowing mode toggle, the per-mode browsable item list with its
/// quantity stepper and Add Item button, and the persistent Selected Items
/// cart with per-item quantity editing, Remove, "+ Add another item", and
/// Continue, via acicstance-app's `app/screens/SchoolSupplies.tsx`.
/// `ssGetQty`/`ssChangeBrowseQty`/`ssAddItem`/`ssChangeCartQty`/
/// `ssRemoveItem` (~line 2379-2406) are reproduced as plain state updates
/// instead of DOM re-renders, but the same rules apply throughout: quantity
/// is chosen before adding, capped at `avail`, frozen once out of stock or
/// already added, and Continue clears only the CURRENT mode's cart (~line
/// 2495-2496) while leaving the other mode's untouched. Reached from Home's
/// carousel or the Services Directory (Phase 8, `openService()` routes both
/// to the same screen); its back button always returns Home, matching the
/// source's `closeSchoolSupplies()` (~line 2525), which is not conditional
/// on entry point the way Hygiene/Reviewer Hub's `fromHome` is.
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
  final _listKey = GlobalKey();

  List<SchoolSupplyItem> get _items => _mode == SchoolSuppliesMode.granting ? ssGrantingItems : ssBorrowingItems;
  _ModeState get _current => _byMode[_mode]!;
  String get _listLabel => _mode == SchoolSuppliesMode.granting ? 'School Supplies' : 'School Essentials';

  // Lazily defaults an item's pending quantity to 1 (0 if out of stock) the
  // first time it's browsed — ports `ssGetQty()` (~line 2379) as a pure read
  // instead of a memoizing side effect.
  int _getQty(String name, int avail) => _current.qty[name] ?? (avail > 0 ? 1 : 0);

  void _patchMode(_ModeState Function(_ModeState) patch) {
    setState(() => _byMode = {..._byMode, _mode: patch(_current)});
  }

  void _changeBrowseQty(String name, int avail, int delta) {
    final next = (_getQty(name, avail) + delta).clamp(1, avail == 0 ? 1 : avail);
    _patchMode((s) => s.copyWith(qty: {...s.qty, name: next}));
  }

  void _addItem(String name) {
    _patchMode((s) => s.copyWith(added: {...s.added, name: true}));
  }

  void _changeCartQty(String name, int avail, int delta) {
    final cur = _current.qty[name] ?? 1;
    final next = (cur + delta).clamp(1, avail == 0 ? 1 : avail);
    _patchMode((s) => s.copyWith(qty: {...s.qty, name: next}));
  }

  void _removeItem(String name) {
    _patchMode((s) {
      final qty = {...s.qty}..remove(name);
      final added = {...s.added}..remove(name);
      return s.copyWith(qty: qty, added: added);
    });
  }

  void _handleContinue() {
    final addedNames = _current.added.keys.toList();
    final n = addedNames.length;
    final msg = _mode == SchoolSuppliesMode.granting
        ? 'Request sent for $n item type${n == 1 ? '' : 's'} — pick up at the CICS help desk.'
        : 'Borrow request sent for $n item type${n == 1 ? '' : 's'} — you’ll be notified once it’s ready.';
    context.read<ToastStore>().show(msg, ToastType.success);
    _patchMode((_) => _emptyModeState);
  }

  void _scrollToList() {
    final ctx = _listKey.currentContext;
    if (ctx == null) return;
    final reducedMotion = MediaQuery.of(ctx).disableAnimations;
    Scrollable.ensureVisible(
      ctx,
      duration: reducedMotion ? Duration.zero : const Duration(milliseconds: 320),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final items = _items;
    final current = _current;
    final addedNames = current.added.keys.toList();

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
                AppBackButton(onPressed: widget.onBack, semanticLabel: 'Back to Home'),
                const SizedBox(width: 12),
                Text('School Supplies', style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary)),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Get essential school supplies or borrow useful academic equipment.',
                  style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary).copyWith(height: 1.55),
                ),
                const SizedBox(height: 16),
                Column(
                  children: [
                    ModeCard(
                      icon: ssIcon('pen', colors.blueLight, size: 24),
                      name: 'School Supplies Granting',
                      desc: 'Receive basic school supplies for your academic needs.',
                      selected: _mode == SchoolSuppliesMode.granting,
                      onPressed: () => setState(() => _mode = SchoolSuppliesMode.granting),
                    ),
                    const SizedBox(height: 10),
                    ModeCard(
                      icon: BorrowBoxIcon(color: colors.blueLight, size: 24),
                      name: 'School Essentials Borrowing',
                      desc: 'Borrow useful academic essentials and return them after use.',
                      selected: _mode == SchoolSuppliesMode.borrowing,
                      onPressed: () => setState(() => _mode = SchoolSuppliesMode.borrowing),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Column(
                  key: _listKey,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _listLabel.toUpperCase(),
                      style: AppFont.interBold(fontSize: 10.5, color: colors.textTertiary).copyWith(letterSpacing: 1),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        boxShadow: AppTheme.of(context).shadows.card,
                      ),
                      child: Column(
                        children: [
                          for (final (i, item) in items.indexed)
                            SupplyItemRow(
                              item: item,
                              qty: _getQty(item.name, item.avail),
                              added: current.added[item.name] ?? false,
                              onChangeQty: (delta) => _changeBrowseQty(item.name, item.avail, delta),
                              onAdd: () => _addItem(item.name),
                              isLast: i == items.length - 1,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SelectedItemsCard(
                  mode: _mode,
                  items: items,
                  addedNames: addedNames,
                  qty: current.qty,
                  onChangeQty: (name, delta) =>
                      _changeCartQty(name, items.firstWhere((it) => it.name == name).avail, delta),
                  onRemove: _removeItem,
                  onAddAnother: _scrollToList,
                  onContinue: _handleContinue,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
