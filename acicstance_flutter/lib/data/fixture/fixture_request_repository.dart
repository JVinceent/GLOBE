import 'dart:async';

import '../../models/models.dart';
import '../fixture_data/my_requests.dart' as my_requests_fixture;
import '../fixture_data/printing.dart' as printing_fixture;
import '../fixture_data/transactions.dart' as transactions_fixture;
import '../repositories/request_repository.dart';

/// [RequestRepository] over the local fixtures, with just enough in-memory
/// state for the B3/B4 flows to behave offline: cancelling the active ticket
/// removes it, and submitting returns a believable receipt. Nothing is
/// persisted. One instance per [Repositories.fixture] call, so tests don't
/// share state.
class FixtureRequestRepository implements RequestRepository {
  FixtureRequestRepository();

  final _changes = StreamController<void>.broadcast();
  final _cancelled = <String>{};
  var _nextTicket = 1060;
  var _nextRef = 521;

  static final _activeDetail = RequestDetail(
    id: transactions_fixture.queueTicket.requestId!,
    refCode: transactions_fixture.queueTicket.requestId!,
    serviceName: transactions_fixture.queueTicket.serviceName,
    state: RequestState.queued,
    createdAt: DateTime(2024, 12, 16, 9, 41),
    ticketNumber: transactions_fixture.queueTicket.myTicketNumber,
    aheadCount: transactions_fixture.queueTicket.aheadCount,
    nowServing: transactions_fixture.queueTicket.nowServingNumber,
    pickupLocation: 'CICSSC Office, Ground Floor, Left Wing',
    print: const PrintJobDetail(
      fileName: 'Thesis_Chapter_3.pdf',
      paper: 'Long Bond Paper',
      color: 'Black & White',
      quality: 'High Quality',
      arrangement: 'Collated',
      copies: 2,
      total: 4.50,
    ),
  );

  @override
  Future<QueueTicket?> activeTicket() async {
    final ticket = transactions_fixture.queueTicket;
    return _cancelled.contains(ticket.requestId) ? null : ticket;
  }

  @override
  Future<List<RequestStatusItem>> requestStatus() async => my_requests_fixture.requestStatusItems;

  @override
  Future<List<InProgressItem>> inProgress() async => my_requests_fixture.inProgressItems;

  @override
  Future<List<ToReceiveItem>> toReceive() async => my_requests_fixture.toReceiveItems;

  @override
  Future<List<ToRateItem>> toRate() async => my_requests_fixture.toRateItems;

  @override
  Future<List<Transaction>> history() async => transactions_fixture.allTransactions;

  /// A borrow that's out with the student (B4) — View Request for items.
  static final _loanDetail = RequestDetail(
    id: 'TXN-0518',
    refCode: 'TXN-0518',
    serviceName: 'School Essentials Borrowing',
    state: RequestState.inProgress,
    createdAt: DateTime(2024, 12, 16, 8, 30),
    pickupLocation: 'CICSSC Office, Ground Floor, Left Wing',
    items: const [RequestItemLine(name: 'Scientific Calculator', qty: 1, loan: true)],
  );

  @override
  Future<RequestDetail?> request(String id) async {
    if (id == _loanDetail.id) return _loanDetail;
    if (id != _activeDetail.id) return null;
    if (!_cancelled.contains(id)) return _activeDetail;
    return RequestDetail(
      id: _activeDetail.id,
      refCode: _activeDetail.refCode,
      serviceName: _activeDetail.serviceName,
      state: RequestState.cancelled,
      createdAt: _activeDetail.createdAt,
      ticketNumber: _activeDetail.ticketNumber,
      pickupLocation: _activeDetail.pickupLocation,
      print: _activeDetail.print,
    );
  }

  @override
  Future<PrintReceipt> submitPrint(PrintSubmission submission) async {
    if (submission.file.size > maxPrintFileBytes) throw const RequestException(RequestFailure.fileTooLarge);
    PrintPriceModifier modifier(List<PrintPriceModifier> list, String name) =>
        list.firstWhere((m) => m.name == name, orElse: () => throw const RequestException(RequestFailure.invalidOptions));
    final total = quotePrintTotal(
      paper: printing_fixture.paperTypes.firstWhere(
        (p) => p.name == submission.paper,
        orElse: () => throw const RequestException(RequestFailure.invalidOptions),
      ),
      quality: modifier(printing_fixture.qualities, submission.quality),
      color: modifier(printing_fixture.colorTypes, submission.color),
      copies: submission.copies,
    );
    final n = _nextTicket++;
    return PrintReceipt(
      requestId: 'TXN-0${n - 543}',
      refCode: 'TXN-0${n - 543}',
      ticketNumber: '#24-0$n',
      total: total,
    );
  }

  @override
  Future<ItemReceipt> submitItems(List<ItemRequestLine> lines) async {
    if (lines.isEmpty || lines.any((l) => l.qty < 1 || l.qty > 10)) {
      throw const RequestException(RequestFailure.invalidItems);
    }
    final ref = 'TXN-0${_nextRef++}';
    return ItemReceipt(requestId: ref, refCode: ref);
  }

  @override
  Future<SlotReservation> reserveSlot({required String categoryId, String? itemId}) async {
    final now = DateTime.now();
    final ref = 'TXN-0${_nextRef++}';
    // The prototype's "Next opening: 2:30 PM".
    return SlotReservation(requestId: ref, refCode: ref, startsAt: DateTime(now.year, now.month, now.day, 14, 30));
  }

  @override
  Future<void> watchItem(String itemId) async {}

  @override
  Future<void> cancel(String requestId) async {
    if (requestId != _activeDetail.id || _cancelled.contains(requestId)) {
      throw const RequestException(RequestFailure.notCancellable);
    }
    _cancelled.add(requestId);
    _changes.add(null);
  }

  @override
  Stream<void> changes() => _changes.stream;
}
