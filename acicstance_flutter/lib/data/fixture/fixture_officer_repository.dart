import 'dart:async';

import '../../models/models.dart';
import '../repositories/officer_repository.dart';

/// [OfficerRepository] with a small in-memory print queue and item desk, so
/// the officer screens can be demoed and tested offline. Advancing really
/// moves things; completing removes them.
class FixtureOfficerRepository implements OfficerRepository {
  FixtureOfficerRepository();

  final _changes = StreamController<void>.broadcast();

  final List<OfficerPrintJob> _jobs = [
    OfficerPrintJob(
      requestId: 'TXN-0514',
      refCode: 'TXN-0514',
      ticketNumber: '#24-01047',
      studentName: 'Maria Santos',
      srCode: '22-01234',
      state: RequestState.inProgress,
      createdAt: DateTime(2024, 12, 16, 9, 12),
      job: const PrintJobDetail(
        fileName: 'Lab_Report_4.pdf',
        paper: 'Short Bond Paper',
        color: 'Black & White',
        quality: 'Standard',
        arrangement: 'Collated',
        copies: 1,
        total: 1.25,
      ),
    ),
    OfficerPrintJob(
      requestId: 'TXN-0516',
      refCode: 'TXN-0516',
      ticketNumber: '#24-01059',
      studentName: 'Juan Dela Cruz',
      srCode: '21-00000',
      state: RequestState.queued,
      createdAt: DateTime(2024, 12, 16, 9, 41),
      job: const PrintJobDetail(
        fileName: 'Thesis_Chapter_3.pdf',
        paper: 'Long Bond Paper',
        color: 'Black & White',
        quality: 'High Quality',
        arrangement: 'Collated',
        copies: 2,
        total: 4.50,
        pageRange: '1-12',
      ),
    ),
  ];

  final List<OfficerItemRequest> _items = [
    OfficerItemRequest(
      requestId: 'TXN-0520',
      refCode: 'TXN-0520',
      studentName: 'Maria Santos',
      srCode: '22-01234',
      categoryName: 'School Supplies Granting',
      state: RequestState.submitted,
      createdAt: DateTime(2024, 12, 16, 10, 2),
      items: const [RequestItemLine(name: 'Notebook', qty: 2), RequestItemLine(name: 'Ballpen', qty: 1)],
    ),
    OfficerItemRequest(
      requestId: 'TXN-0518',
      refCode: 'TXN-0518',
      studentName: 'Juan Dela Cruz',
      srCode: '21-00000',
      categoryName: 'School Essentials Borrowing',
      state: RequestState.inProgress,
      createdAt: DateTime(2024, 12, 16, 8, 30),
      items: const [RequestItemLine(name: 'Scientific Calculator', qty: 1, loan: true)],
    ),
  ];

  final List<StockItem> _stock = [
    const StockItem(id: 'pocket-wifi', categoryName: 'WiFi', name: 'Pocket WiFi Unit', available: 2, total: 4),
    const StockItem(id: 'ballpen', categoryName: 'School Supplies Granting', name: 'Ballpen', available: 30),
  ];

  static const _targets = [
    SlotTarget(categoryId: 'printing', label: 'Printing Slots'),
    SlotTarget(categoryId: 'binding', label: 'Binding Slots'),
  ];

  final List<SlotInfo> _slots = [];
  var _slotSeq = 0;

  final List<Member> _members = [
    const Member(id: 'm1', name: 'Juan Dela Cruz', srCode: '21-00000', role: UserRole.student),
    const Member(id: 'm2', name: 'Olive Officer', srCode: '20-00001', role: UserRole.officer),
  ];

  @override
  Future<List<StockItem>> stockItems() async => List.unmodifiable(_stock);

  @override
  Future<void> setStock(String itemId, {required int available, int? total}) async {
    if (available < 0 || (total != null && available > total)) throw const RequestException(RequestFailure.invalidStock);
    final i = _stock.indexWhere((s) => s.id == itemId);
    if (i < 0) throw const RequestException(RequestFailure.notFound);
    final s = _stock[i];
    _stock[i] = StockItem(id: s.id, categoryName: s.categoryName, name: s.name, available: available, total: total);
  }

  @override
  Future<List<SlotTarget>> slotTargets() async => _targets;

  @override
  Future<List<SlotInfo>> upcomingSlots() async => List.unmodifiable(_slots);

  @override
  Future<void> addSlot(NewSlot s) async {
    _slots
      ..add(SlotInfo(
        id: 'slot-${_slotSeq++}',
        label: s.target.label,
        startsAt: s.startsAt,
        endsAt: s.startsAt.add(Duration(minutes: s.minutes)),
        capacity: s.capacity,
        booked: 0,
      ))
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
  }

  @override
  Future<void> removeSlot(String slotId) async => _slots.removeWhere((s) => s.id == slotId && s.removable);

  @override
  Future<List<Member>> members(String query) async {
    final q = query.trim().toLowerCase();
    return [
      for (final m in _members)
        if (q.isEmpty || m.name.toLowerCase().contains(q) || (m.srCode ?? '').contains(q)) m,
    ];
  }

  @override
  Future<void> setRole(String userId, UserRole role) async {
    final i = _members.indexWhere((m) => m.id == userId);
    if (i < 0) throw const RequestException(RequestFailure.notFound);
    final m = _members[i];
    _members[i] = Member(id: m.id, name: m.name, srCode: m.srCode, role: role);
  }

  // --- console, part 2 ----------------------------------------------------------

  final List<EventDraft> _events = [
    const EventDraft(
      id: 'acicstance-launch',
      badge: 'CICS',
      name: 'aCICStance Launch',
      description: 'Meet the aCICStance Corner team.',
      dateLabel: 'August 20, 2026',
      timeLabel: '10:00 AM',
      location: 'CICS Lobby',
    ),
  ];

  final List<FaqDraft> _faqs = [
    const FaqDraft(id: 'is-printing-free', question: 'Is printing free?', answer: 'Yes, for CICS students.'),
  ];

  @override
  Future<void> cancelRequest(String requestId) async {
    final before = _items.length + _jobs.length;
    _items.removeWhere((r) => r.requestId == requestId);
    _jobs.removeWhere((j) => j.requestId == requestId);
    if (_items.length + _jobs.length == before) throw const RequestException(RequestFailure.notFound);
    _changes.add(null);
  }

  @override
  Future<List<EventDraft>> consoleEvents() async => List.unmodifiable(_events);

  @override
  Future<void> saveEvent(EventDraft e) async {
    final i = e.id == null ? -1 : _events.indexWhere((x) => x.id == e.id);
    final saved = EventDraft(
      id: e.id ?? consoleSlug(e.name),
      badge: e.badge,
      name: e.name,
      description: e.description,
      dateLabel: e.dateLabel,
      timeLabel: e.timeLabel,
      location: e.location,
      isPublished: e.isPublished,
    );
    i < 0 ? _events.add(saved) : _events[i] = saved;
  }

  @override
  Future<void> deleteEvent(String id) async => _events.removeWhere((e) => e.id == id);

  @override
  Future<List<FaqDraft>> consoleFaqs() async => List.unmodifiable(_faqs);

  @override
  Future<void> saveFaq(FaqDraft f) async {
    final i = f.id == null ? -1 : _faqs.indexWhere((x) => x.id == f.id);
    final saved = FaqDraft(
      id: f.id ?? consoleSlug(f.question),
      question: f.question,
      answer: f.answer,
      isPublished: f.isPublished,
    );
    i < 0 ? _faqs.add(saved) : _faqs[i] = saved;
  }

  @override
  Future<void> deleteFaq(String id) async => _faqs.removeWhere((f) => f.id == id);

  @override
  Future<List<OfficerPrintJob>> printQueue() async => List.unmodifiable(_jobs);

  @override
  Future<List<OfficerItemRequest>> itemRequests() async => List.unmodifiable(_items);

  @override
  Future<void> advance(String requestId, RequestState to) async {
    final k = _items.indexWhere((r) => r.requestId == requestId);
    if (k >= 0) {
      final ok = _items[k].nextStep == to || (to == RequestState.rejected && _items[k].state == RequestState.submitted);
      if (!ok) throw const RequestException(RequestFailure.unknown, 'invalid_transition');
      if (to == RequestState.completed || to == RequestState.rejected) {
        _items.removeAt(k);
      } else {
        _items[k] = _items[k].copyWith(state: to);
      }
      _changes.add(null);
      return;
    }
    final i = _jobs.indexWhere((j) => j.requestId == requestId);
    if (i < 0) throw const RequestException(RequestFailure.notFound);
    if (_jobs[i].state.nextPrintStep != to) throw const RequestException(RequestFailure.unknown, 'invalid_transition');
    if (to == RequestState.completed) {
      _jobs.removeAt(i);
    } else {
      _jobs[i] = _jobs[i].copyWith(state: to);
    }
    _changes.add(null);
  }

  @override
  Future<Uri> fileUrl(OfficerPrintJob job) async => Uri.parse('https://example.com/files/${job.job.fileName}');

  @override
  Stream<void> changes() => _changes.stream;
}
