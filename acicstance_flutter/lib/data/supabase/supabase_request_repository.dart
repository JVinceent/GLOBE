import 'dart:async';
import 'dart:math';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../models/models.dart';
import '../repositories/request_repository.dart';
import 'supabase_errors.dart';

/// [RequestRepository] over `requests` + `print_jobs` (migration 0005) and
/// `request_items` (0006).
///
/// Every list is a filter over the student's own rows (§3.3). The filter on
/// `user_id` is explicit: officers can read everyone's requests (RLS), but
/// their own Inbox must still show only their own.
class SupabaseRequestRepository implements RequestRepository {
  SupabaseRequestRepository(this._client);

  final sb.SupabaseClient _client;

  /// `queue_ahead` / `queue_now_serving` are computed columns (SQL functions
  /// over a `requests` row); `print_jobs` is one-to-one so it embeds as an
  /// object, `points_ledger` and `request_items` as lists.
  static const _columns =
      'id, ref_code, kind, status, queue_day, queue_number, pickup_location, created_at, ready_at, completed_at, '
      'queue_ahead, queue_now_serving, service:services(name), category:inventory_categories(name), '
      'print:print_jobs(file_name, paper, color, quality, arrangement, page_range, copies, total_price), '
      'items:request_items(item_id, name, qty, is_loan), slot:slots(starts_at), '
      'points:points_ledger(delta)';

  String? get _uid => _client.auth.currentUser?.id;

  /// The signed-in student's requests in [states], newest first. Signed-out
  /// (or guest) callers simply have none.
  Future<List<Map<String, dynamic>>> _mine(
    List<RequestState> states, {
    bool? rated,
    String? kind,
    int limit = 50,
  }) async {
    final uid = _uid;
    if (uid == null) return const [];
    return guardRequest(() async {
      var query = _client
          .from('requests')
          .select(_columns)
          .eq('user_id', uid)
          .inFilter('status', [for (final s in states) s.dbName]);
      if (rated != null) query = query.eq('rated', rated);
      if (kind != null) query = query.eq('kind', kind);
      return await query.order('created_at', ascending: false).limit(limit);
    });
  }

  static const _open = [RequestState.queued, RequestState.inProgress];

  /// The Active Request card is a print job (it shows a queue ticket).
  @override
  Future<QueueTicket?> activeTicket() async {
    final rows = await _mine(_open, kind: 'printing', limit: 1);
    return rows.isEmpty ? null : _ticket(rows.first);
  }

  @override
  Future<List<InProgressItem>> inProgress() async {
    final rows = await _mine(_open);
    // The newest open print job is the Active Request card; the rest — and
    // borrowed items on loan — list here.
    final activeId = rows.where((r) => r['kind'] == 'printing').firstOrNull?['id'];
    return [
      for (final r in rows)
        if (r['id'] != activeId)
          InProgressItem(
            id: r['ref_code'] as String,
            serviceName: _serviceName(r),
            date: _longDate(_time(r['created_at'])),
            detailLine: _print(r)?.summary ?? _itemsSummary(r) ?? 'Processing request',
            aheadCount: (r['queue_ahead'] as int?) ?? 0,
            stages: _stages(r),
          ),
    ];
  }

  @override
  Future<List<RequestStatusItem>> requestStatus() async {
    final rows = await _mine(const [RequestState.submitted, RequestState.approved, RequestState.rejected]);
    return [
      for (final r in rows)
        RequestStatusItem(
          id: r['ref_code'] as String,
          serviceName: _serviceName(r),
          date: _shortDate(_time(r['created_at'])),
          status: switch (RequestState.parse(r['status'])) {
            RequestState.approved => ApprovalStatus.approved,
            RequestState.rejected => ApprovalStatus.rejected,
            _ => ApprovalStatus.pending,
          },
        ),
    ];
  }

  @override
  Future<List<ToReceiveItem>> toReceive() async {
    final rows = await _mine(const [RequestState.ready]);
    return [
      for (final r in rows)
        ToReceiveItem(
          id: r['ref_code'] as String,
          serviceName: _serviceName(r),
          txnId: r['ref_code'] as String,
          readySince: 'Ready since ${_shortDate(_time(r['ready_at'] ?? r['created_at']))}',
          pickupLocation: (r['pickup_location'] as String?) ?? 'CICSSC Office',
        ),
    ];
  }

  @override
  Future<List<ToRateItem>> toRate() async {
    final rows = await _mine(const [RequestState.completed], rated: false);
    return [
      for (final r in rows)
        ToRateItem(
          id: r['ref_code'] as String,
          serviceName: _serviceName(r),
          txnId: r['ref_code'] as String,
          completedDate: _shortDate(_time(r['completed_at'] ?? r['created_at'])),
        ),
    ];
  }

  @override
  Future<List<Transaction>> history() async {
    final rows = await _mine(const [RequestState.completed, RequestState.cancelled]);
    return [
      for (final r in rows)
        Transaction(
          id: r['ref_code'] as String,
          name: _serviceName(r),
          date: _shortDate(_time(r['created_at'])),
          pts: '${[for (final p in (r['points'] as List? ?? const [])) (p as Map)['delta'] as int].fold(0, (a, b) => a + b)} pts',
          status: RequestState.parse(r['status']) == RequestState.completed
              ? RequestStatus.completed
              : RequestStatus.cancelled,
          label: RequestState.parse(r['status']).labelFor(loan: _isLoan(r)),
        ),
    ];
  }

  @override
  Future<RequestDetail?> request(String id) async {
    final uid = _uid;
    if (uid == null) return null;
    final r = await guardRequest(
      () => _client.from('requests').select(_columns).eq('id', id).eq('user_id', uid).maybeSingle(),
    );
    if (r == null) return null;
    return RequestDetail(
      id: r['id'] as String,
      refCode: r['ref_code'] as String,
      serviceName: _serviceName(r),
      state: RequestState.parse(r['status']),
      createdAt: _time(r['created_at']),
      ticketNumber: _ticketNumber(r, 'queue_number'),
      aheadCount: (r['queue_ahead'] as int?) ?? 0,
      nowServing: _ticketNumber(r, 'queue_now_serving'),
      pickupLocation: r['pickup_location'] as String?,
      print: _print(r),
      items: _items(r),
      slotStart: _slotStart(r),
    );
  }

  static DateTime? _slotStart(Map<String, dynamic> r) =>
      (r['slot'] as Map?)?['starts_at'] == null ? null : _time((r['slot'] as Map)['starts_at']);

  @override
  Future<PrintReceipt> submitPrint(PrintSubmission s) => guardRequest(() async {
    final uid = _uid;
    if (uid == null) throw const RequestException(RequestFailure.notSignedIn);
    if (s.file.size > maxPrintFileBytes) throw const RequestException(RequestFailure.fileTooLarge);
    final ext = s.file.name.contains('.') ? s.file.name.split('.').last.toLowerCase() : '';
    final contentType = _contentTypes[ext];
    if (contentType == null) throw const RequestException(RequestFailure.fileTypeNotAllowed);

    // Storage keys allow a limited character set; the original name is kept
    // in print_jobs.file_name for display.
    final safeName = s.file.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final path = '$uid/${_randomId()}/$safeName';
    await _client.storage
        .from('print-files')
        .uploadBinary(path, s.file.bytes, fileOptions: sb.FileOptions(contentType: contentType));

    // If this fails the upload is left behind; officers can clear old files
    // from Storage (an automatic cleanup is a later task — BACKEND.md B3).
    final res = await _client.rpc<Map<String, dynamic>>('submit_print_request', params: {
      'p_file_path': path,
      'p_file_name': s.file.name,
      'p_paper': s.paper,
      'p_color': s.color,
      'p_quality': s.quality,
      'p_arrangement': s.arrangement,
      'p_page_range': s.pageRange,
      'p_copies': s.copies,
    });
    return PrintReceipt(
      requestId: res['request_id'] as String,
      refCode: res['ref_code'] as String,
      ticketNumber: formatTicketNumber(DateTime.parse(res['queue_day'] as String), res['queue_number'] as int),
      total: (res['total'] as num).toDouble(),
    );
  });

  @override
  Future<ItemReceipt> submitItems(List<ItemRequestLine> lines) async {
    if (_uid == null) throw const RequestException(RequestFailure.notSignedIn);
    try {
      final res = await guardRequest(
        () => _client.rpc<Map<String, dynamic>>('create_request', params: {
          'p_items': [
            for (final l in lines) {'item_id': l.itemId, 'qty': l.qty},
          ],
        }),
      );
      return ItemReceipt(requestId: res['request_id'] as String, refCode: res['ref_code'] as String);
    } on RequestException catch (e) {
      // Same server error as printing's, different copy.
      if (e.failure == RequestFailure.tooManyOpenRequests) {
        throw RequestException(RequestFailure.tooManyOpenItemRequests, e.detail);
      }
      rethrow;
    }
  }

  @override
  Future<SlotReservation> reserveSlot({required String categoryId, String? itemId}) async {
    if (_uid == null) throw const RequestException(RequestFailure.notSignedIn);
    final res = await guardRequest(
      () => _client.rpc<Map<String, dynamic>>('reserve_slot', params: {'p_category_id': categoryId, 'p_item_id': itemId}),
    );
    return SlotReservation(
      requestId: res['request_id'] as String,
      refCode: res['ref_code'] as String,
      startsAt: _time(res['starts_at']),
    );
  }

  @override
  Future<void> watchItem(String itemId) async {
    if (_uid == null) throw const RequestException(RequestFailure.notSignedIn);
    await guardRequest(() => _client.rpc<void>('watch_item', params: {'p_item_id': itemId}));
  }

  @override
  Future<void> cancel(String requestId) =>
      guardRequest(() => _client.rpc<void>('cancel_request', params: {'p_request_id': requestId}));

  @override
  Stream<void> changes() {
    final uid = _uid;
    if (uid == null) return const Stream.empty();
    sb.RealtimeChannel? channel;
    late final StreamController<void> controller;
    controller = StreamController<void>.broadcast(
      onListen: () {
        void emit(sb.PostgresChangePayload _) => controller.add(null);
        channel = _client
            .channel(uniqueChannel('my-requests'))
            .onPostgresChanges(
              event: sb.PostgresChangeEvent.all,
              schema: 'public',
              table: 'requests',
              filter: sb.PostgresChangeFilter(type: sb.PostgresChangeFilterType.eq, column: 'user_id', value: uid),
              callback: emit,
            )
            // "Now Serving" / "N ahead" move when OTHER students' jobs move.
            .onPostgresChanges(event: sb.PostgresChangeEvent.all, schema: 'public', table: 'queue_counters', callback: emit)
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

  // --- mapping ------------------------------------------------------------------

  static QueueTicket _ticket(Map<String, dynamic> r) {
    final state = RequestState.parse(r['status']);
    final ahead = (r['queue_ahead'] as int?) ?? 0;
    return QueueTicket(
      requestId: r['id'] as String,
      serviceName: _serviceName(r),
      nowServingNumber: _ticketNumber(r, 'queue_now_serving') ?? '—',
      myTicketNumber: _ticketNumber(r, 'queue_number') ?? (r['ref_code'] as String),
      aheadCount: ahead,
      waitMinutesLabel: '~${ahead * 6} min wait',
      stages: printStages(state),
      canCancel: state.studentCancellable,
    );
  }

  /// The inventory category says more than the service ("School Essentials
  /// Borrowing" vs "School Supplies"); WiFi / SIM / Donation have no service.
  static String _serviceName(Map<String, dynamic> r) =>
      ((r['category'] as Map?)?['name'] as String?) ?? ((r['service'] as Map?)?['name'] as String?) ?? 'Request';

  static List<RequestItemLine> _items(Map<String, dynamic> r) => [
    for (final i in (r['items'] as List? ?? const []).cast<Map<String, dynamic>>())
      RequestItemLine(
        itemId: i['item_id'] as String?,
        name: i['name'] as String,
        qty: i['qty'] as int,
        loan: i['is_loan'] == true,
      ),
  ];

  static bool _isLoan(Map<String, dynamic> r) => _items(r).any((i) => i.loan);

  /// "2 × Notebook, 1 × Ballpen", or null for a print job.
  static String? _itemsSummary(Map<String, dynamic> r) {
    final items = _items(r);
    if (items.isEmpty) return null;
    final list = items.map((i) => i.label).join(', ');
    return RequestState.parse(r['status']) == RequestState.inProgress && _isLoan(r) ? 'On loan · $list' : list;
  }

  static List<QueueStage> _stages(Map<String, dynamic> r) {
    final state = RequestState.parse(r['status']);
    return r['kind'] == 'printing' ? printStages(state) : itemStages(state, loan: _isLoan(r));
  }

  static String? _ticketNumber(Map<String, dynamic> r, String column) {
    final n = r[column] as int?;
    final day = r['queue_day'] as String?;
    return n == null || day == null ? null : formatTicketNumber(DateTime.parse(day), n);
  }

  static PrintJobDetail? _print(Map<String, dynamic> r) {
    final p = r['print'] as Map<String, dynamic>?;
    if (p == null) return null;
    return PrintJobDetail(
      fileName: p['file_name'] as String,
      paper: p['paper'] as String,
      color: p['color'] as String,
      quality: p['quality'] as String,
      arrangement: p['arrangement'] as String,
      pageRange: p['page_range'] as String?,
      copies: p['copies'] as int,
      total: (p['total_price'] as num).toDouble(),
    );
  }

  static DateTime _time(Object? iso) => DateTime.parse(iso as String).toLocal();

  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  /// "Dec 05" — the prototype's history date style.
  static String _shortDate(DateTime d) => '${_months[d.month - 1]} ${d.day.toString().padLeft(2, '0')}';

  /// "Dec 16, 2024"
  static String _longDate(DateTime d) => '${_months[d.month - 1]} ${d.day}, ${d.year}';

  static const _contentTypes = {
    'pdf': 'application/pdf',
    'doc': 'application/msword',
    'docx': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'gif': 'image/gif',
    'webp': 'image/webp',
  };

  static final _random = Random.secure();

  static String _randomId() =>
      [for (var i = 0; i < 8; i++) _random.nextInt(256).toRadixString(16).padLeft(2, '0')].join();
}
