import 'package:flutter/foundation.dart';

import '../../models/models.dart';

/// Shared state/logic behind the single-list "compact item-selection/
/// request" flow — ports `hgGetQty`/`hgChangeBrowseQty`/`hgAddItem`/
/// `hgChangeCartQty`/`hgRemoveItem` and Reviewer Hub's identical `rh*`
/// siblings (~line 2548-2571 / 2709-2732 of INDEX.HTML) as one
/// [ChangeNotifier] both [HygieneScreen] and [ReviewerHubScreen] own, since
/// both screens' underlying logic is structurally identical in the source —
/// only the item fixture and the Selected Items continue-label/toast text
/// differ per screen, via acicstance-app's `app/screens/resourceRequest/
/// useResourceRequestList.ts`.
///
/// [getQty] is a pure read (defaults an unbrowsed item's quantity to 1, 0 if
/// out of stock) rather than the source's memoizing read — same technique
/// already used for School Supplies (Phase 12): nothing depends on the
/// quantity being persisted into state until it's actually changed or the
/// item is added, at which point [ResourceCart]'s own `qty[name] ?? 1`
/// fallback covers an item added without ever touching its stepper.
class ResourceRequestController extends ChangeNotifier {
  Map<String, int> _qty = const {};
  Map<String, bool> _added = const {};

  Map<String, int> get qty => _qty;
  Map<String, bool> get added => _added;
  List<String> get addedNames => _added.keys.toList();

  int getQty(String name, int avail) => _qty[name] ?? (avail > 0 ? 1 : 0);

  void changeBrowseQty(String name, int avail, int delta) {
    final cur = getQty(name, avail);
    final next = (cur + delta).clamp(1, avail == 0 ? 1 : avail);
    _qty = {..._qty, name: next};
    notifyListeners();
  }

  void addItem(String name) {
    _added = {..._added, name: true};
    notifyListeners();
  }

  void changeCartQty(String name, int avail, int delta) {
    final cur = _qty[name] ?? 1;
    final next = (cur + delta).clamp(1, avail == 0 ? 1 : avail);
    _qty = {..._qty, name: next};
    notifyListeners();
  }

  void removeItem(String name) {
    _qty = {..._qty}..remove(name);
    _added = {..._added}..remove(name);
    notifyListeners();
  }

  /// The cart as request lines for `create_request` (B4). An item added
  /// without touching its stepper counts as 1.
  List<ItemRequestLine> linesFor(List<ResourceItem> items) => [
    for (final item in items)
      if (_added[item.name] ?? false) ItemRequestLine(itemId: item.id ?? item.name, name: item.name, qty: _qty[item.name] ?? 1),
  ];

  void reset() {
    _qty = const {};
    _added = const {};
    notifyListeners();
  }
}
