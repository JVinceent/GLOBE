import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../models/models.dart';
import '../repositories/officer_repository.dart';
import 'supabase_errors.dart';

/// [OfficerRepository] over `requests` (officers can read every row — RLS),
/// `advance_request`, and signed URLs from the private `print-files` bucket.
/// Item requests (B4) add `request_items`.
class SupabaseOfficerRepository implements OfficerRepository {
  SupabaseOfficerRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  Future<List<OfficerPrintJob>> printQueue() => guardRequest(() async {
    final rows = await _client
        .from('requests')
        .select(
          'id, ref_code, status, queue_day, queue_number, created_at, '
          'student:profiles!requests_user_id_fkey(full_name, sr_code), '
          'print:print_jobs(file_path, file_name, paper, color, quality, arrangement, page_range, copies, total_price)',
        )
        .eq('kind', 'printing')
        .inFilter('status', [RequestState.queued.dbName, RequestState.inProgress.dbName, RequestState.ready.dbName])
        .order('queue_day', ascending: true)
        .order('queue_number', ascending: true);
    return [
      for (final r in rows)
        if (r['print'] case final Map<String, dynamic> p)
          OfficerPrintJob(
            requestId: r['id'] as String,
            refCode: r['ref_code'] as String,
            ticketNumber: formatTicketNumber(DateTime.parse(r['queue_day'] as String), r['queue_number'] as int),
            studentName: ((r['student'] as Map?)?['full_name'] as String?) ?? 'Student',
            srCode: (r['student'] as Map?)?['sr_code'] as String?,
            state: RequestState.parse(r['status']),
            createdAt: DateTime.parse(r['created_at'] as String).toLocal(),
            job: PrintJobDetail(
              fileName: p['file_name'] as String,
              filePath: p['file_path'] as String,
              paper: p['paper'] as String,
              color: p['color'] as String,
              quality: p['quality'] as String,
              arrangement: p['arrangement'] as String,
              pageRange: p['page_range'] as String?,
              copies: p['copies'] as int,
              total: (p['total_price'] as num).toDouble(),
            ),
          ),
    ];
  });

  @override
  Future<List<OfficerItemRequest>> itemRequests() => guardRequest(() async {
    final rows = await _client
        .from('requests')
        .select(
          'id, ref_code, status, created_at, '
          'student:profiles!requests_user_id_fkey(full_name, sr_code), '
          'category:inventory_categories(name), items:request_items(name, qty, is_loan), slot:slots(starts_at)',
        )
        // Print jobs have no category; item requests and reservations do.
        .not('category_id', 'is', null)
        .inFilter('status', [
          RequestState.submitted.dbName,
          RequestState.approved.dbName,
          RequestState.ready.dbName,
          RequestState.inProgress.dbName,
        ])
        .order('created_at', ascending: true);
    return [
      for (final r in rows)
        OfficerItemRequest(
          requestId: r['id'] as String,
          refCode: r['ref_code'] as String,
          studentName: ((r['student'] as Map?)?['full_name'] as String?) ?? 'Student',
          srCode: (r['student'] as Map?)?['sr_code'] as String?,
          categoryName: ((r['category'] as Map?)?['name'] as String?) ?? 'Items',
          state: RequestState.parse(r['status']),
          createdAt: DateTime.parse(r['created_at'] as String).toLocal(),
          slotStart: (r['slot'] as Map?)?['starts_at'] == null
              ? null
              : DateTime.parse((r['slot'] as Map)['starts_at'] as String).toLocal(),
          items: [
            for (final i in (r['items'] as List? ?? const []).cast<Map<String, dynamic>>())
              RequestItemLine(name: i['name'] as String, qty: i['qty'] as int, loan: i['is_loan'] == true),
          ],
        ),
    ];
  });

  // --- console (B5) — direct table writes, allowed by the officer RLS
  // policies (admins: set_user_role) --------------------------------------------

  @override
  Future<List<StockItem>> stockItems() => guardRequest(() async {
    final rows = await _client
        .from('inventory_items')
        .select('id, name, stock_available, stock_total, sort, category:inventory_categories(name, sort)')
        .eq('is_active', true)
        .not('stock_available', 'is', null);
    int catSort(Map<String, dynamic> r) => ((r['category'] as Map?)?['sort'] as int?) ?? 0;
    final sorted = [...rows]
      ..sort((a, b) {
        final c = catSort(a).compareTo(catSort(b));
        return c != 0 ? c : (a['sort'] as int).compareTo(b['sort'] as int);
      });
    return [
      for (final r in sorted)
        StockItem(
          id: r['id'] as String,
          categoryName: ((r['category'] as Map?)?['name'] as String?) ?? '',
          name: r['name'] as String,
          available: r['stock_available'] as int,
          total: r['stock_total'] as int?,
        ),
    ];
  });

  @override
  Future<void> setStock(String itemId, {required int available, int? total}) => guardRequest(() async {
    if (available < 0 || (total != null && available > total)) throw const RequestException(RequestFailure.invalidStock);
    await _client.from('inventory_items').update({'stock_available': available, 'stock_total': total}).eq('id', itemId);
  });

  @override
  Future<List<SlotTarget>> slotTargets() => guardRequest(() async {
    final (cats, subjects) = await (
      _client.from('inventory_categories').select('id, summary_title').inFilter('id', ['printing', 'binding']),
      _client
          .from('inventory_items')
          .select('id, name')
          .eq('category_id', 'tutoring')
          .eq('item_group', 'slot')
          .eq('is_active', true)
          .order('sort', ascending: true),
    ).wait;
    return [
      for (final c in cats)
        SlotTarget(categoryId: c['id'] as String, label: (c['summary_title'] as String?) ?? c['id'] as String),
      for (final s in subjects)
        SlotTarget(categoryId: 'tutoring', itemId: s['id'] as String, label: 'Tutoring · ${s['name']}'),
    ];
  });

  @override
  Future<List<SlotInfo>> upcomingSlots() => guardRequest(() async {
    final rows = await _client
        .from('slots')
        .select('id, starts_at, ends_at, capacity, booked, item:inventory_items(name), category:inventory_categories(summary_title)')
        .eq('is_active', true)
        .gt('starts_at', DateTime.now().toUtc().toIso8601String())
        .order('starts_at', ascending: true)
        .limit(200);
    return [
      for (final r in rows)
        SlotInfo(
          id: r['id'] as String,
          label: ((r['item'] as Map?)?['name'] as String?) ??
              ((r['category'] as Map?)?['summary_title'] as String?) ??
              'Slot',
          startsAt: DateTime.parse(r['starts_at'] as String).toLocal(),
          endsAt: DateTime.parse(r['ends_at'] as String).toLocal(),
          capacity: r['capacity'] as int,
          booked: r['booked'] as int,
        ),
    ];
  });

  @override
  Future<void> addSlot(NewSlot s) => guardRequest(() async {
    await _client.from('slots').insert({
      'category_id': s.target.categoryId,
      'item_id': s.target.itemId,
      'starts_at': s.startsAt.toUtc().toIso8601String(),
      'ends_at': s.startsAt.add(Duration(minutes: s.minutes)).toUtc().toIso8601String(),
      'capacity': s.capacity,
    });
  });

  @override
  Future<void> removeSlot(String slotId) => guardRequest(() async {
    // `booked = 0` server-side too, so a slot booked a moment ago stays.
    await _client.from('slots').update({'is_active': false}).eq('id', slotId).eq('booked', 0);
  });

  @override
  Future<List<Member>> members(String query) => guardRequest(() async {
    // Characters PostgREST's `or` filter treats as syntax are dropped.
    final q = query.replaceAll(RegExp(r'[,()%*\\]'), ' ').trim();
    var request = _client.from('profiles').select('id, full_name, sr_code, role');
    if (q.isNotEmpty) request = request.or('full_name.ilike.%$q%,sr_code.ilike.%$q%');
    final rows = await request.order('full_name', ascending: true).limit(30);
    return [
      for (final r in rows)
        Member(
          id: r['id'] as String,
          name: (r['full_name'] as String?) ?? '—',
          srCode: r['sr_code'] as String?,
          role: UserRole.parse(r['role'] as String?),
        ),
    ];
  });

  @override
  Future<void> setRole(String userId, UserRole role) => guardRequest(
    () => _client.rpc<void>('set_user_role', params: {'target': userId, 'new_role': role.name}),
  );

  // --- console, part 2 ----------------------------------------------------------
  // events / faqs: the B2 "officers write" RLS policy allows these directly.

  @override
  Future<void> cancelRequest(String requestId) =>
      guardRequest(() => _client.rpc<void>('cancel_request', params: {'p_request_id': requestId}));

  @override
  Future<List<EventDraft>> consoleEvents() => guardRequest(() async {
    final rows = await _client
        .from('events')
        .select('id, badge, name, description, date_label, time_label, location, is_published')
        .order('sort', ascending: true);
    return [
      for (final r in rows)
        EventDraft(
          id: r['id'] as String,
          badge: r['badge'] as String,
          name: r['name'] as String,
          description: r['description'] as String,
          dateLabel: r['date_label'] as String,
          timeLabel: r['time_label'] as String,
          location: r['location'] as String,
          isPublished: r['is_published'] as bool,
        ),
    ];
  });

  @override
  Future<void> saveEvent(EventDraft e) => guardRequest(() async {
    final row = {
      'badge': e.badge,
      'name': e.name,
      'description': e.description,
      'date_label': e.dateLabel,
      'time_label': e.timeLabel,
      'location': e.location,
      'is_published': e.isPublished,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
    if (e.id case final id?) {
      await _client.from('events').update(row).eq('id', id);
    } else {
      await _client.from('events').insert({...row, 'id': consoleSlug(e.name), 'sort': await _nextSort('events')});
    }
  });

  @override
  Future<void> deleteEvent(String id) => guardRequest(() => _client.from('events').delete().eq('id', id));

  @override
  Future<List<FaqDraft>> consoleFaqs() => guardRequest(() async {
    final rows = await _client.from('faqs').select('id, question, answer, is_published').order('sort', ascending: true);
    return [
      for (final r in rows)
        FaqDraft(
          id: r['id'] as String,
          question: r['question'] as String,
          answer: r['answer'] as String,
          isPublished: r['is_published'] as bool,
        ),
    ];
  });

  @override
  Future<void> saveFaq(FaqDraft f) => guardRequest(() async {
    final row = {
      'question': f.question,
      'answer': f.answer,
      'is_published': f.isPublished,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
    if (f.id case final id?) {
      await _client.from('faqs').update(row).eq('id', id);
    } else {
      await _client.from('faqs').insert({...row, 'id': consoleSlug(f.question), 'sort': await _nextSort('faqs')});
    }
  });

  @override
  Future<void> deleteFaq(String id) => guardRequest(() => _client.from('faqs').delete().eq('id', id));

  /// New rows go to the end of the list.
  Future<int> _nextSort(String table) async {
    final last = await _client.from(table).select('sort').order('sort', ascending: false).limit(1).maybeSingle();
    return ((last?['sort'] as int?) ?? 0) + 1;
  }

  @override
  Future<void> advance(String requestId, RequestState to) => guardRequest(
    () => _client.rpc<void>('advance_request', params: {'p_request_id': requestId, 'p_to': to.dbName}),
  );

  @override
  Future<Uri> fileUrl(OfficerPrintJob job) => guardRequest(() async {
    final path = job.job.filePath;
    if (path == null) throw const RequestException(RequestFailure.notFound);
    // Ten minutes is enough to open and print; the link can't be reused later.
    return Uri.parse(await _client.storage.from('print-files').createSignedUrl(path, 600));
  });

  @override
  Stream<void> changes() {
    sb.RealtimeChannel? channel;
    late final StreamController<void> controller;
    controller = StreamController<void>.broadcast(
      onListen: () {
        channel = _client
            .channel(uniqueChannel('officer-requests'))
            .onPostgresChanges(
              event: sb.PostgresChangeEvent.all,
              schema: 'public',
              table: 'requests',
              callback: (_) => controller.add(null),
            )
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
}
