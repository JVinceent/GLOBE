/// School Supplies (Phase 12). Two independent modes — Granting (give away,
/// no return) and Borrowing (loan, returned after use) — each with its own
/// item list, per-item quantity, and cart, ported from `ssGrantingItems`/
/// `ssBorrowingItems`/`ssQty`/`ssAdded` (INDEX.HTML ~line 2351-2374) via
/// acicstance-app's `app/data/types.ts`. Switching modes never clears the
/// other mode's in-progress cart.
library;

enum SchoolSuppliesMode { granting, borrowing }

class SchoolSupplyItem {
  const SchoolSupplyItem({this.id, required this.name, required this.icon, required this.avail});

  /// `inventory_items.id` (B4) — what a request sends. Null in fixtures,
  /// where the name stands in.
  final String? id;

  final String name;

  /// Icon key into the shared School Supplies icon set (SS_ICON in the source).
  final String icon;

  /// Units currently available; 0 = out of stock.
  final int avail;
}
