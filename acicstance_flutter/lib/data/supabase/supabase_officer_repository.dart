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
