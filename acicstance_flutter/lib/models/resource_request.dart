/// Resource Request (Phase 13). The shared "compact item-selection/request"
/// list+cart system reused by Hygiene Essentials Granting and Reviewer Hub —
/// structurally identical to School Supplies' single-mode item list
/// (ssItems/ssQty/ssAdded vs hgItems/hgQty/hgAdded vs rhItems/rhQty/rhAdded in
/// the source), generalized here since this phase explicitly builds it to be
/// shared by two screens at once (Migration.md's "why combined" for Phase 13:
/// "they exercise the same reusable resource-request component system").
/// Ported from acicstance-app's `app/data/types.ts`.
library;

class ResourceItem {
  const ResourceItem({
    this.id,
    required this.name,
    required this.icon,
    required this.avail,
    this.action,
    this.addedLabel,
  });

  /// `inventory_items.id` (B4) — what a request sends. Null in fixtures,
  /// where the name stands in.
  final String? id;

  final String name;

  /// Icon key into the shared resource-request icon set (SS_ICON in the source).
  final String icon;

  /// Units currently available; 0 = out of stock.
  final int avail;

  /// CTA verb shown before adding; defaults to 'Add Item' (School Supplies/
  /// Hygiene style) when null. Reviewer Hub overrides per-item ('Borrow' for
  /// physical materials, 'Receive' for the digital lecture-access item).
  final String? action;

  /// Label shown once added; defaults to '✓ Added' when null.
  final String? addedLabel;
}
