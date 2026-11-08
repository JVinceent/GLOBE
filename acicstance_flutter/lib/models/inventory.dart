/// Inventory (Phase 9 / 10). `kind` distinguishes four different
/// presentations that the ORIGINAL explicitly renders differently — do not
/// collapse them. Ported from acicstance-app's `app/data/types.ts`.
library;

import 'status.dart';

enum InventoryKind { items, slots, application, links }

/// Action verbs the original maps to a prototype toast (`invPerformAction` in
/// INDEX.HTML). [access] is an explicit stub — its destination screen does
/// not exist in the source and must NOT be invented during migration.
enum InventoryAction {
  borrow,
  request,
  reserve,
  reservePrintingSlot,
  reserveBindingSlot,
  reserveTutoringSlot,
  joinQueue,
  notifyMe,
  requestSupport,
  receive,
  access,
}

/// The source's `InventoryAction` is a plain string union (`'Borrow'`,
/// `'Reserve Printing Slot'`, ...) used directly as both the CTA button
/// label and the `invPerformAction()` message-map lookup key — this getter
/// is that same literal string, ported 1:1 (`lib/screens/inventory/
/// actions.dart` builds the toast messages off of it).
extension InventoryActionLabel on InventoryAction {
  String get label => switch (this) {
        InventoryAction.borrow => 'Borrow',
        InventoryAction.request => 'Request',
        InventoryAction.reserve => 'Reserve',
        InventoryAction.reservePrintingSlot => 'Reserve Printing Slot',
        InventoryAction.reserveBindingSlot => 'Reserve Binding Slot',
        InventoryAction.reserveTutoringSlot => 'Reserve Tutoring Slot',
        InventoryAction.joinQueue => 'Join Queue',
        InventoryAction.notifyMe => 'Notify Me',
        InventoryAction.requestSupport => 'Request Support',
        InventoryAction.receive => 'Receive',
        InventoryAction.access => 'Access',
      };
}

class InventoryItem {
  const InventoryItem({
    this.id,
    required this.name,
    this.sub,
    required this.status,
    this.next,
    this.queue,
    required this.action,
    required this.info,
  });

  /// `inventory_items.id` (B4) — what a Borrow / Request sends. Null in
  /// fixtures, where the name stands in.
  final String? id;

  final String name;
  final String? sub;
  final StatusPillData status;

  /// Next restock/availability date string, e.g. "Aug 28".
  final String? next;

  /// Queue-length note shown instead of [next] when relevant, e.g. "6
  /// students waiting".
  final String? queue;
  final InventoryAction action;
  final String info;
}

class InventorySummary {
  const InventorySummary({
    required this.title,
    required this.status,
    required this.sub,
    required this.action,
    required this.info,
  });

  final String title;
  final StatusPillData status;
  final String sub;
  final InventoryAction action;
  final String info;
}

enum InventoryLinkAction { submit, referral, track }

class InventoryLink {
  const InventoryLink({required this.label, required this.sub, required this.action});

  final String label;
  final String sub;
  final InventoryLinkAction action;
}

class InventoryCategory {
  const InventoryCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.status,
    required this.kind,
    required this.blurb,
    this.donated = false,
    this.items,
    this.materials,
    this.slots,
    this.summary,
    this.links,
  });

  final String id;
  final String name;

  /// Icon key into the shared inventory icon set (INV_ICON in the source).
  final String icon;
  final StatusPillData status;
  final InventoryKind kind;
  final String blurb;

  /// True for the one community-donated category (Donation Drive).
  final bool donated;
  final List<InventoryItem>? items;
  final List<InventoryItem>? materials;
  final List<InventoryItem>? slots;
  final InventorySummary? summary;
  final List<InventoryLink>? links;
}
