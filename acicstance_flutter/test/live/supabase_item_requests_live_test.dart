@Tags(['live'])
library;

import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:acicstance_flutter/data/supabase/supabase_catalog_repository.dart';
import 'package:acicstance_flutter/data/supabase/supabase_officer_repository.dart';
import 'package:acicstance_flutter/data/supabase/supabase_request_repository.dart';
import 'package:acicstance_flutter/models/models.dart';

/// B4 exit check against a real Supabase stack (LOCAL Docker only — it
/// creates users and edits stock): two students race for the last unit and
/// exactly one gets it; a borrow goes through the desk and comes back into
/// stock; the student's lists follow along. Skipped unless configured:
///
///   SUPABASE_URL=http://127.0.0.1:54321 SUPABASE_PUBLISHABLE_KEY=... \
///   SUPABASE_SERVICE_KEY=... flutter test test/live
///
/// SUPABASE_SERVICE_KEY only promotes the test officer and sets up stock —
/// never commit it.
void main() {
  final env = Platform.environment;
  final url = env['SUPABASE_URL'];
  final key = env['SUPABASE_PUBLISHABLE_KEY'];
  final serviceKey = env['SUPABASE_SERVICE_KEY'];
  final skip = (url == null || key == null || serviceKey == null)
      ? 'set SUPABASE_URL + SUPABASE_PUBLISHABLE_KEY + SUPABASE_SERVICE_KEY to run'
      : false;

  late SupabaseClient admin;
  late SupabaseClient ana;
  late SupabaseClient ben;
  late SupabaseOfficerRepository desk;

  final run = Random().nextInt(900000) + 100000;

  Future<SupabaseClient> signUp(String sr, String name) async {
    final client = SupabaseClient(
      url!,
      key!,
      authOptions: const AuthClientOptions(autoRefreshToken: false, authFlowType: AuthFlowType.implicit),
    );
    final res = await client.auth.signUp(
      email: '$sr@g.batstate-u.edu.ph',
      password: 'live-test-password',
      data: {'full_name': name, 'sr_code': sr, 'privacy_consent_version': 'live-test'},
    );
    expect(res.session, isNotNull, reason: 'local stack must have email confirmation off');
    return client;
  }

  Future<void> setStock(String category, String name, int available) => admin
      .from('inventory_items')
      .update({'stock_available': available})
      .eq('category_id', category)
      .eq('name', name);

  Future<SchoolSupplyItem> borrowable(SupabaseClient as, String name) async =>
      (await SupabaseCatalogRepository(as).schoolSupplies(SchoolSuppliesMode.borrowing))
          .firstWhere((i) => i.name == name);

  setUpAll(() async {
    if (skip != false) return;
    admin = SupabaseClient(url!, serviceKey!);
    ana = await signUp('ia-$run', 'Item Ana');
    ben = await signUp('ib-$run', 'Item Ben');
    final officer = await signUp('io-$run', 'Item Officer');
    await admin.from('profiles').update({'role': 'officer'}).eq('id', officer.auth.currentUser!.id);
    desk = SupabaseOfficerRepository(officer);
  });

  test('two students race for the last unit: exactly one gets it', () async {
    await setStock('borrowing', 'Umbrella', 1);
    final umbrella = await borrowable(ana, 'Umbrella');
    expect(umbrella.avail, 1);
    final line = [ItemRequestLine(itemId: umbrella.id!, name: umbrella.name, qty: 1)];

    final results = await Future.wait([
      SupabaseRequestRepository(ana).submitItems(line).then<Object>((r) => r, onError: (Object e) => e),
      SupabaseRequestRepository(ben).submitItems(line).then<Object>((r) => r, onError: (Object e) => e),
    ]);

    expect(results.whereType<ItemReceipt>(), hasLength(1));
    expect(
      results.whereType<RequestException>().single.failure,
      RequestFailure.outOfStock,
    );
    expect((await borrowable(ana, 'Umbrella')).avail, 0);

    // Tidy up: whoever won cancels, and the umbrella is back.
    final winner = results.indexWhere((r) => r is ItemReceipt) == 0 ? ana : ben;
    await SupabaseRequestRepository(winner).cancel(results.whereType<ItemReceipt>().single.requestId);
    expect((await borrowable(ana, 'Umbrella')).avail, 1);
  }, skip: skip);

  test('a borrow goes through the desk and comes back into stock', () async {
    await setStock('borrowing', 'Stapler', 2);
    final requests = SupabaseRequestRepository(ana);
    final stapler = await borrowable(ana, 'Stapler');
    final receipt = await requests.submitItems([ItemRequestLine(itemId: stapler.id!, name: stapler.name, qty: 2)]);
    expect((await borrowable(ana, 'Stapler')).avail, 0, reason: 'reserved on submit');

    final pending = await requests.requestStatus();
    expect(pending.map((r) => (r.id, r.serviceName, r.status)),
        contains((receipt.refCode, 'School Essentials Borrowing', ApprovalStatus.pending)));
    expect(await requests.activeTicket(), isNull, reason: 'the Active Request card is for print jobs');

    final atDesk = (await desk.itemRequests()).firstWhere((r) => r.requestId == receipt.requestId);
    expect(atDesk.studentName, 'Item Ana');
    expect(atDesk.items.single.label, '2 × Stapler');
    expect(atDesk.nextStep, RequestState.ready);

    await desk.advance(receipt.requestId, RequestState.ready);
    expect((await requests.toReceive()).map((r) => r.txnId), contains(receipt.refCode));

    await expectLater(
      desk.advance(receipt.requestId, RequestState.completed),
      throwsA(isA<RequestException>()),
      reason: 'a loan must be picked up before it can come back',
    );
    await desk.advance(receipt.requestId, RequestState.inProgress);
    final onLoan = (await requests.inProgress()).firstWhere((r) => r.id == receipt.refCode);
    expect(onLoan.detailLine, 'On loan · 2 × Stapler');
    final detail = await requests.request(receipt.requestId);
    expect(detail?.isLoan, isTrue);
    expect(detail?.canCancel, isFalse);

    await desk.advance(receipt.requestId, RequestState.completed);
    expect((await borrowable(ana, 'Stapler')).avail, 2, reason: 'returned');
    final past = (await requests.history()).firstWhere((t) => t.id == receipt.refCode);
    expect(past.status, RequestStatus.completed);
  }, skip: skip, timeout: const Timeout(Duration(minutes: 1)));

  test('rejecting gives the stock back; a mixed cart is refused', () async {
    await setStock('supplies-granting', 'Glue', 4);
    final granting = await SupabaseCatalogRepository(ben).schoolSupplies(SchoolSuppliesMode.granting);
    final glue = granting.firstWhere((i) => i.name == 'Glue');
    final requests = SupabaseRequestRepository(ben);
    final receipt = await requests.submitItems([ItemRequestLine(itemId: glue.id!, name: glue.name, qty: 3)]);

    await desk.advance(receipt.requestId, RequestState.rejected);
    final after = await SupabaseCatalogRepository(ben).schoolSupplies(SchoolSuppliesMode.granting);
    expect(after.firstWhere((i) => i.name == 'Glue').avail, 4);

    final soap = (await SupabaseCatalogRepository(ben).hygieneItems()).firstWhere((i) => i.name == 'Soap');
    await expectLater(
      requests.submitItems([
        ItemRequestLine(itemId: glue.id!, name: glue.name, qty: 1),
        ItemRequestLine(itemId: soap.id!, name: soap.name, qty: 1),
      ]),
      throwsA(isA<RequestException>().having((e) => e.failure, 'failure', RequestFailure.invalidItems)),
    );
  }, skip: skip);

  test('officer console (B5): stock, slots and member search work against the real tables', () async {
    final stock = await desk.stockItems();
    final glue = stock.firstWhere((s) => s.name == 'Glue');
    await desk.setStock(glue.id, available: 7, total: glue.total);
    expect((await desk.stockItems()).firstWhere((s) => s.id == glue.id).available, 7);

    final targets = await desk.slotTargets();
    expect(targets.map((t) => t.label), containsAll(['Printing Slots', 'Binding Slots']));
    final start = DateTime.now().add(const Duration(days: 3));
    await desk.addSlot(NewSlot(target: targets.first, startsAt: start, minutes: 30, capacity: 2));
    final slot = (await desk.upcomingSlots()).firstWhere((s) => s.startsAt.difference(start).inSeconds.abs() < 2);
    await desk.removeSlot(slot.id);
    expect((await desk.upcomingSlots()).map((s) => s.id), isNot(contains(slot.id)));

    expect((await desk.members('Item Ana')).single.role, UserRole.student);
    await expectLater(
      desk.setRole((await desk.members('Item Ana')).single.id, UserRole.officer),
      throwsA(isA<RequestException>().having((e) => e.failure, 'failure', RequestFailure.notAllowed)),
      reason: 'only admins change roles',
    );
  }, skip: skip);

  test('Reviewer Hub list: lent resources say Borrow, the lecture link says Receive', () async {
    final items = await SupabaseCatalogRepository(ana).reviewerItems();
    expect(items.map((i) => i.name), contains('Past Exams'));
    expect(items.firstWhere((i) => i.name == 'Past Exams').action, 'Borrow');
    expect(items.firstWhere((i) => i.name.startsWith('Recorded Lecture')).action, 'Receive');
  }, skip: skip);
}
