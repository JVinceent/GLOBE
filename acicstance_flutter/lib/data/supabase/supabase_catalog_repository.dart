import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../content/service_styles.dart';
import '../../models/models.dart';
import '../repositories/catalog_repository.dart';
import 'supabase_errors.dart';

/// [CatalogRepository] over the B2 catalog tables (migration 0003).
///
/// Inventory items are read from `inventory_items_display`, which derives
/// status, subtitle and the Borrow / Notify Me button from stock. The School
/// Supplies / Hygiene / Reviewer Hub request lists are the same rows (those
/// with a `request_icon` — migration 0006).
class SupabaseCatalogRepository implements CatalogRepository {
  SupabaseCatalogRepository(this._client);

  final sb.SupabaseClient _client;

  // --- services, events, FAQs ------------------------------------------------

  @override
  Future<List<Service>> services() async {
    final rows = await _client.from('services').select('id, name, description').order('sort', ascending: true);
    return [for (final r in rows) _service(r)];
  }

  @override
  Future<Service?> service(String id) async {
    final r = await _client.from('services').select('id, name, description').eq('id', id).maybeSingle();
    return r == null ? null : _service(r);
  }

  static Service _service(Map<String, dynamic> r) =>
      styledService(id: r['id'] as String, name: r['name'] as String, description: r['description'] as String);

  static const _eventColumns = 'id, badge, name, description, date_label, time_label, location, image_asset';

  @override
  Future<List<EventItem>> events() async {
    // RLS also lets officers read hidden rows (for the console) — the
    // student-facing list shows published ones only, for everyone.
    final rows =
        await _client.from('events').select(_eventColumns).eq('is_published', true).order('sort', ascending: true);
    return [for (final r in rows) _event(r)];
  }

  @override
  Future<EventItem?> event(String id) async {
    final r = await _client.from('events').select(_eventColumns).eq('id', id).maybeSingle();
    return r == null ? null : _event(r);
  }

  static EventItem _event(Map<String, dynamic> r) => EventItem(
        id: r['id'] as String,
        badge: r['badge'] as String,
        name: r['name'] as String,
        desc: r['description'] as String,
        date: r['date_label'] as String,
        time: r['time_label'] as String,
        location: r['location'] as String,
        imageAsset: r['image_asset'] as String?,
      );

  @override
  Future<List<FaqEntry>> faqs() async {
    final rows = await _client
        .from('faqs')
        .select('id, question, answer')
        .eq('is_published', true)
        .order('sort', ascending: true);
    return [
      for (final r in rows) FaqEntry(id: r['id'] as String, q: r['question'] as String, a: r['answer'] as String),
    ];
  }

  // --- inventory --------------------------------------------------------------

  @override
  Future<List<InventoryCategory>> inventoryCategories() => _loadCategories();

  @override
  Future<InventoryCategory?> inventoryCategory(String id) async {
    final list = await _loadCategories(onlyId: id);
    return list.isEmpty ? null : list.first;
  }

  /// Three plain queries joined in Dart (simpler and more predictable than
  /// embedding a view in PostgREST).
  ///
  /// NOTE: postgrest-dart's `order()` defaults to DESCENDING — always pass
  /// `ascending: true` for display order (caught by test/live).
  Future<List<InventoryCategory>> _loadCategories({String? onlyId}) async {
    var catQuery = _client.from('inventory_categories').select();
    var itemQuery = _client.from('inventory_items_display').select();
    var linkQuery = _client.from('inventory_links').select();
    var slotQuery = _client.from('slot_availability').select();
    if (onlyId != null) {
      catQuery = catQuery.eq('id', onlyId);
      itemQuery = itemQuery.eq('category_id', onlyId);
      linkQuery = linkQuery.eq('category_id', onlyId);
      slotQuery = slotQuery.eq('category_id', onlyId);
    }
    final (cats, items, links, slots) = await (
      catQuery.order('sort', ascending: true),
      itemQuery.order('sort', ascending: true),
      linkQuery.order('sort', ascending: true),
      slotQuery,
    ).wait;

    // Slot categories (B4 part 2): availability comes from real slots, not
    // the seeded sample copy. No slots yet = FULL.
    final slotRows = [for (final s in slots) _SlotRow.from(s)];
    _SlotRow slotsFor(String categoryId, {String? itemId, bool wholeCategory = false}) => _SlotRow.sum([
      for (final s in slotRows)
        if (s.categoryId == categoryId && (wholeCategory || s.itemId == itemId)) s,
    ]);

    List<InventoryItem>? itemsFor(String categoryId, String group) {
      final list = [
        for (final r in items)
          if (r['category_id'] == categoryId && r['item_group'] == group)
            group == 'slot' ? _slotItem(_item(r), slotsFor(categoryId, itemId: r['id'] as String)) : _item(r),
      ];
      return list.isEmpty ? null : list;
    }

    return [
      for (final c in cats)
        InventoryCategory(
          id: c['id'] as String,
          name: c['name'] as String,
          icon: c['icon'] as String,
          status: c['kind'] == 'slots'
              ? slotsFor(c['id'] as String, wholeCategory: true).categoryStatus
              : _status(c['status_label'], c['status_type']),
          kind: _enum(InventoryKind.values, c['kind']),
          blurb: c['blurb'] as String,
          donated: c['donated'] as bool,
          items: itemsFor(c['id'] as String, 'item'),
          materials: itemsFor(c['id'] as String, 'material'),
          slots: itemsFor(c['id'] as String, 'slot'),
          summary: c['summary_title'] == null
              ? null
              : InventorySummary(
                  title: c['summary_title'] as String,
                  status: c['kind'] == 'slots'
                      ? slotsFor(c['id'] as String, wholeCategory: true).summaryStatus
                      : _status(c['summary_status_label'], c['summary_status_type']),
                  sub: _summarySub(c, slotsFor(c['id'] as String, wholeCategory: true)),
                  action: _enum(InventoryAction.values, c['summary_action']),
                  info: (c['summary_info'] as String?) ?? '',
                ),
          links: () {
            final list = [
              for (final l in links)
                if (l['category_id'] == c['id'])
                  InventoryLink(
                    label: l['label'] as String,
                    sub: l['sub'] as String,
                    action: _enum(InventoryLinkAction.values, l['action']),
                  ),
            ];
            return list.isEmpty ? null : list;
          }(),
        ),
    ];
  }

  /// "Next opening: 2:30 PM" when the seeded copy is that line; other subs
  /// (binding materials, tutoring hint) stay.
  static String _summarySub(Map<String, dynamic> c, _SlotRow slots) {
    final sub = (c['summary_sub'] as String?) ?? '';
    if (c['kind'] != 'slots' || !sub.startsWith('Next opening')) return sub;
    final next = slots.nextOpen;
    return next == null ? 'No openings right now' : 'Next opening: ${formatSlotTime(next)}';
  }

  /// A tutoring subject with its real places: Reserve while open, else Join Queue.
  static InventoryItem _slotItem(InventoryItem i, _SlotRow s) => InventoryItem(
        id: i.id,
        name: i.name,
        sub: i.sub,
        status: s.open > 0
            ? StatusPillData(label: '${s.open} SLOT${s.open == 1 ? '' : 'S'} LEFT', type: StatusType.positive)
            : const StatusPillData(label: 'FULL', type: StatusType.unavailable),
        next: s.open > 0 ? null : i.next,
        queue: i.queue,
        action: s.open > 0 ? InventoryAction.reserve : InventoryAction.joinQueue,
        info: s.open > 0 ? 'One-on-one or small group session with a volunteer tutor.' : i.info,
      );

  static InventoryItem _item(Map<String, dynamic> r) => InventoryItem(
        id: r['id'] as String,
        name: r['name'] as String,
        sub: r['display_sub'] as String?,
        status: _status(r['display_status_label'], r['display_status_type']),
        next: r['next_available'] as String?,
        queue: r['queue_note'] as String?,
        action: _enum(InventoryAction.values, r['action']),
        info: (r['info'] as String?) ?? '',
      );

  static StatusPillData _status(Object? label, Object? type) => StatusPillData(
        label: (label as String?) ?? '',
        type: _enum(StatusType.values, type, fallback: StatusType.informational),
      );

  /// Parses an enum by name; unknown values (e.g. added server-side before
  /// the app knows them) fall back instead of crashing old installs.
  static T _enum<T extends Enum>(List<T> values, Object? raw, {T? fallback}) =>
      values.firstWhere((v) => v.name == raw, orElse: () => fallback ?? values.first);

  @override
  Stream<void> inventoryChanges() {
    // Nullable, not `late final`: a broadcast stream can be listened to again
    // after its last listener leaves, which opens a fresh channel.
    sb.RealtimeChannel? channel;
    late final StreamController<void> controller;
    controller = StreamController<void>.broadcast(
      onListen: () {
        void emit(sb.PostgresChangePayload _) => controller.add(null);
        channel = _client
            .channel(uniqueChannel('inventory-changes'))
            .onPostgresChanges(event: sb.PostgresChangeEvent.all, schema: 'public', table: 'inventory_items', callback: emit)
            .onPostgresChanges(
                event: sb.PostgresChangeEvent.all, schema: 'public', table: 'inventory_categories', callback: emit)
            // Slot availability shows on the same screens (B4 part 2).
            .onPostgresChanges(event: sb.PostgresChangeEvent.all, schema: 'public', table: 'slots', callback: emit)
            .subscribe();
      },
      onCancel: () {
        final c = channel;
        channel = null;
        if (c != null) _client.removeChannel(c);
      },
    );
    return controller.stream;
  }

  // --- print options ------------------------------------------------------------

  @override
  Future<PrintOptions> printOptions() async {
    final rows = await _client.from('print_options').select('kind, name, size, rate, price_add').order('sort', ascending: true);
    List<Map<String, dynamic>> of(String kind) => [for (final r in rows) if (r['kind'] == kind) r];
    double toDouble(Object? v) => (v as num?)?.toDouble() ?? 0;
    PrintPriceModifier modifier(Map<String, dynamic> r) =>
        PrintPriceModifier(name: r['name'] as String, add: toDouble(r['price_add']));
    return PrintOptions(
      paperTypes: [
        for (final r in of('paper'))
          PrintPaperType(name: r['name'] as String, size: (r['size'] as String?) ?? '', rate: toDouble(r['rate'])),
      ],
      qualities: [for (final r in of('quality')) modifier(r)],
      arrangements: [for (final r in of('arrangement')) modifier(r)],
      colorTypes: [for (final r in of('color')) modifier(r)],
      pagesOptions: [for (final r in of('pages')) PrintTileOption(name: r['name'] as String)],
    );
  }

  // --- request lists (B4) ---------------------------------------------------------

  /// The request list of one inventory category, in display order.
  Future<List<Map<String, dynamic>>> _requestList(String categoryId) async => await _client
      .from('inventory_items_display')
      .select('id, name, request_icon, stock_available, is_loan')
      .eq('category_id', categoryId)
      .not('request_icon', 'is', null)
      .order('sort', ascending: true);

  static int _avail(Map<String, dynamic> r) => (r['stock_available'] as int?) ?? 0;

  @override
  Future<List<SchoolSupplyItem>> schoolSupplies(SchoolSuppliesMode mode) async {
    final rows = await _requestList(switch (mode) {
      SchoolSuppliesMode.granting => 'supplies-granting',
      SchoolSuppliesMode.borrowing => 'borrowing',
    });
    return [
      for (final r in rows)
        SchoolSupplyItem(id: r['id'] as String, name: r['name'] as String, icon: r['request_icon'] as String, avail: _avail(r)),
    ];
  }

  @override
  Future<List<ResourceItem>> hygieneItems() async => [
    for (final r in await _requestList('hygiene-granting'))
      ResourceItem(id: r['id'] as String, name: r['name'] as String, icon: r['request_icon'] as String, avail: _avail(r)),
  ];

  /// Physical resources are lent ("Borrow"), the lecture-access item is given
  /// ("Receive") — the prototype's per-item verbs (rhItems).
  @override
  Future<List<ResourceItem>> reviewerItems() async => [
    for (final r in await _requestList('reviewer'))
      ResourceItem(
        id: r['id'] as String,
        name: r['name'] as String,
        icon: r['request_icon'] as String,
        avail: _avail(r),
        action: r['is_loan'] == true ? 'Borrow' : 'Receive',
        addedLabel: r['is_loan'] == true ? '✓ Borrowed' : '✓ Received',
      ),
  ];
}

/// One `slot_availability` row, or several summed.
class _SlotRow {
  const _SlotRow({this.categoryId = '', this.itemId, this.open = 0, this.nextOpen});

  factory _SlotRow.from(Map<String, dynamic> r) => _SlotRow(
        categoryId: r['category_id'] as String,
        itemId: r['item_id'] as String?,
        open: (r['open_places'] as int?) ?? 0,
        nextOpen: r['next_open'] == null ? null : DateTime.parse(r['next_open'] as String).toLocal(),
      );

  factory _SlotRow.sum(List<_SlotRow> rows) {
    DateTime? next;
    for (final r in rows) {
      if (r.nextOpen != null && (next == null || r.nextOpen!.isBefore(next))) next = r.nextOpen;
    }
    return _SlotRow(open: rows.fold(0, (a, r) => a + r.open), nextOpen: next);
  }

  final String categoryId;
  final String? itemId;
  final int open;
  final DateTime? nextOpen;

  StatusPillData get categoryStatus => open > 0
      ? StatusPillData(label: 'SLOTS AVAILABLE — $open LEFT', type: StatusType.positive)
      : const StatusPillData(label: 'FULL', type: StatusType.unavailable);

  StatusPillData get summaryStatus => open > 0
      ? StatusPillData(label: '$open SLOT${open == 1 ? '' : 'S'} AVAILABLE', type: StatusType.positive)
      : const StatusPillData(label: 'FULL', type: StatusType.unavailable);
}
