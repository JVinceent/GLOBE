@Tags(['live'])
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:acicstance_flutter/data/supabase/supabase_catalog_repository.dart';
import 'package:acicstance_flutter/models/models.dart';

/// Live check of [SupabaseCatalogRepository] against a real Supabase stack
/// (normally the LOCAL Docker one). Skipped unless configured:
///
///   SUPABASE_URL=http://127.0.0.1:54321 SUPABASE_PUBLISHABLE_KEY=... \
///   SUPABASE_SERVICE_KEY=... flutter test test/live
///
/// SUPABASE_SERVICE_KEY is only used to simulate an officer changing stock
/// (realtime check) — local stack only, never commit it.
/// Uses plain `test` (no widget binding) so real HTTP is allowed.
void main() {
  final env = Platform.environment;
  final url = env['SUPABASE_URL'];
  final key = env['SUPABASE_PUBLISHABLE_KEY'];
  final serviceKey = env['SUPABASE_SERVICE_KEY'];
  final skip = (url == null || key == null) ? 'set SUPABASE_URL + SUPABASE_PUBLISHABLE_KEY to run' : false;

  late SupabaseClient client;
  late SupabaseCatalogRepository repo;

  setUpAll(() {
    if (skip != false) return;
    client = SupabaseClient(url!, key!);
    repo = SupabaseCatalogRepository(client);
  });

  test('services come back in order with app-side styles', () async {
    final services = await repo.services();
    expect(services.first.id, 'printing');
    expect(services.first.route, ServiceRoute.printing);
    expect(services.first.imageAsset, 'assets/services/printing.jpg');
    expect(services.where((s) => s.id == 'tutoring').single.route, ServiceRoute.tutoring);
  }, skip: skip);

  test('events, event by id, FAQs', () async {
    final events = await repo.events();
    expect(events, isNotEmpty);
    expect((await repo.event(events.first.id))?.name, events.first.name);
    expect(await repo.event('no-such-event'), isNull);
    expect(await repo.faqs(), isNotEmpty);
  }, skip: skip);

  test('inventory maps categories, items, summary and links', () async {
    final all = await repo.inventoryCategories();
    expect(all.length, 14);

    final wifi = all.firstWhere((c) => c.id == 'wifi');
    final unit = wifi.items!.firstWhere((i) => i.name == 'Pocket WiFi Unit');
    expect(unit.status.label, '2 LEFT');
    expect(unit.status.type, StatusType.attention);
    expect(unit.sub, 'Available: 2 of 4');
    expect(unit.action, InventoryAction.borrow);

    final binding = all.firstWhere((c) => c.id == 'binding');
    expect(binding.summary?.title, 'Binding Slots');
    expect(binding.materials, isNotEmpty);

    final feedback = all.firstWhere((c) => c.id == 'feedback-referral');
    expect(feedback.links?.length, 3);
    expect(feedback.kind, InventoryKind.links);

    expect((await repo.inventoryCategory('tutoring'))?.slots?.length, 4);
    expect(await repo.inventoryCategory('nope'), isNull);
  }, skip: skip);

  test('print options match the prototype prices', () async {
    final o = await repo.printOptions();
    expect(o.paperTypes.map((p) => p.name), contains('Long Bond Paper'));
    expect(o.paperTypes.firstWhere((p) => p.name == 'Legal').rate, 2.5);
    expect(o.qualities.firstWhere((q) => q.name == 'Draft').add, -0.5);
    expect(o.colorTypes.firstWhere((c) => c.name == 'Black & White').add, -0.25);
    expect(o.pagesOptions.length, 2);
  }, skip: skip);

  test('a stock change reaches the app live, and the label follows', () async {
    final officer = SupabaseClient(url!, serviceKey!);
    Future<void> setSoap(int n) => officer
        .from('inventory_items')
        .update({'stock_available': n})
        .eq('category_id', 'hygiene')
        .eq('name', 'Soap');

    final changed = Completer<void>();
    final sub = repo.inventoryChanges().listen((_) {
      if (!changed.isCompleted) changed.complete();
    });
    try {
      await Future<void>.delayed(const Duration(seconds: 5)); // let the channel join (~2–4 s locally)
      await setSoap(0);
      await changed.future.timeout(const Duration(seconds: 10));

      final hygiene = await repo.inventoryCategory('hygiene');
      expect(hygiene!.items!.firstWhere((i) => i.name == 'Soap').status.label, 'OUT OF STOCK');
    } finally {
      await setSoap(6);
      await sub.cancel();
    }
  }, skip: skip != false ? skip : (serviceKey == null ? 'set SUPABASE_SERVICE_KEY to run' : false));
}
