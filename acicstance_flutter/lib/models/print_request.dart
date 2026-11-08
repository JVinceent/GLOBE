/// Real requests (BACKEND.md B3): what a student submits, what the server
/// answers, and how a request looks to the student and to an officer.
library;

import 'dart:typed_data';

import 'item_request.dart';
import 'queue.dart';

/// Matches Postgres `request_status` (BACKEND.md §3.1). [dbName] is the
/// value on the wire (`in_progress`, not `inProgress`).
enum RequestState {
  submitted('submitted'),
  approved('approved'),
  rejected('rejected'),
  queued('queued'),
  inProgress('in_progress'),
  ready('ready'),
  completed('completed'),
  cancelled('cancelled');

  const RequestState(this.dbName);

  final String dbName;

  /// Unknown values (added server-side later) read as [submitted] instead of
  /// crashing old installs.
  static RequestState parse(Object? raw) =>
      values.firstWhere((s) => s.dbName == raw, orElse: () => RequestState.submitted);

  /// What a student may cancel themselves — mirrors `cancel_request`.
  bool get studentCancellable => this == submitted || this == approved || this == queued;

  /// The officer's next step for a print job, or null when there is none.
  RequestState? get nextPrintStep => switch (this) {
    queued => inProgress,
    inProgress => ready,
    ready => completed,
    _ => null,
  };

  /// Status as the student reads it. Borrowed items reuse `in_progress` for
  /// "on loan" (BACKEND.md B4).
  String labelFor({bool loan = false}) => loan && this == inProgress ? 'On loan' : label;

  String get label => switch (this) {
    submitted => 'Submitted',
    approved => 'Approved',
    rejected => 'Rejected',
    queued => 'In Queue',
    inProgress => 'Printing',
    ready => 'Ready for pickup',
    completed => 'Completed',
    cancelled => 'Cancelled',
  };
}

/// The stepper (Uploaded → Queued → Printing → Ready) for a print request,
/// derived from its status — stages are no longer stored data (§3.3).
List<QueueStage> printStages(RequestState state) {
  const labels = ['Uploaded', 'Queued', 'Printing', 'Ready'];
  final current = switch (state) {
    RequestState.submitted || RequestState.approved => 0,
    RequestState.queued => 1,
    RequestState.inProgress => 2,
    RequestState.ready => 3,
    RequestState.completed => 4, // everything done
    RequestState.rejected || RequestState.cancelled => 0,
  };
  return [
    for (final (i, label) in labels.indexed)
      QueueStage(
        label: label,
        state: i < current
            ? QueueStageState.done
            : i == current
            ? QueueStageState.active
            : QueueStageState.pending,
      ),
  ];
}

/// "#26-00012" — the queue number students and the desk call out, in the
/// prototype's `#24-01059` style (2-digit year, then the day's number).
String formatTicketNumber(DateTime queueDay, int queueNumber) =>
    '#${(queueDay.year % 100).toString().padLeft(2, '0')}-${queueNumber.toString().padLeft(5, '0')}';

/// A file picked on the device, ready to upload.
class PrintFile {
  const PrintFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;

  int get size => bytes.length;
}

/// Largest file the `print-files` bucket accepts (20 MB) — matches the
/// "up to 20MB" copy on the upload button.
const int maxPrintFileBytes = 20 * 1024 * 1024;

/// Everything the student chose. Options are sent by NAME (as shown in the
/// app) and the server looks up their prices itself.
class PrintSubmission {
  const PrintSubmission({
    required this.file,
    required this.paper,
    required this.color,
    required this.quality,
    required this.arrangement,
    required this.copies,
    this.pageRange,
  });

  final PrintFile file;
  final String paper;
  final String color;
  final String quality;
  final String arrangement;

  /// Null = all pages; otherwise e.g. "1-3, 5".
  final String? pageRange;
  final int copies;
}

/// The server's answer to a submit: the real ticket and price.
class PrintReceipt {
  const PrintReceipt({
    required this.requestId,
    required this.refCode,
    required this.ticketNumber,
    required this.total,
  });

  final String requestId;
  final String refCode;
  final String ticketNumber;
  final double total;
}

/// The print-specific part of a request.
class PrintJobDetail {
  const PrintJobDetail({
    required this.fileName,
    required this.paper,
    required this.color,
    required this.quality,
    required this.arrangement,
    required this.copies,
    required this.total,
    this.pageRange,
    this.filePath,
  });

  final String fileName;
  final String paper;
  final String color;
  final String quality;
  final String arrangement;
  final String? pageRange;
  final int copies;
  final double total;

  /// Storage path in `print-files` (officers open it via a signed URL).
  final String? filePath;

  /// "Legal · Color · 2 copies"
  String get summary => '$paper · $color · $copies ${copies == 1 ? 'copy' : 'copies'}';

  String get pagesLabel => pageRange ?? 'All Pages';
}

/// One request as the student sees it on the View Request screen.
class RequestDetail {
  const RequestDetail({
    required this.id,
    required this.refCode,
    required this.serviceName,
    required this.state,
    required this.createdAt,
    this.ticketNumber,
    this.aheadCount = 0,
    this.nowServing,
    this.pickupLocation,
    this.print,
    this.items = const [],
    this.slotStart,
  });

  final String id;
  final String refCode;
  final String serviceName;
  final RequestState state;
  final DateTime createdAt;
  final String? ticketNumber;
  final int aheadCount;
  final String? nowServing;
  final String? pickupLocation;
  final PrintJobDetail? print;

  /// What was asked for, for item requests (B4); empty for printing.
  final List<RequestItemLine> items;

  /// Set for a slot reservation (B4 part 2).
  final DateTime? slotStart;

  bool get canCancel => state.studentCancellable;

  /// "Request again" — a finished item request can be sent again as is.
  bool get canRequestAgain =>
      items.isNotEmpty &&
      (state == RequestState.completed || state == RequestState.cancelled || state == RequestState.rejected);

  /// Something here has to come back (a borrow).
  bool get isLoan => items.any((i) => i.loan);
}

/// A print job in the officer's queue.
class OfficerPrintJob {
  const OfficerPrintJob({
    required this.requestId,
    required this.refCode,
    required this.ticketNumber,
    required this.studentName,
    required this.state,
    required this.job,
    required this.createdAt,
    this.srCode,
  });

  final String requestId;
  final String refCode;
  final String ticketNumber;
  final String studentName;
  final String? srCode;
  final RequestState state;
  final PrintJobDetail job;
  final DateTime createdAt;

  OfficerPrintJob copyWith({RequestState? state}) => OfficerPrintJob(
    requestId: requestId,
    refCode: refCode,
    ticketNumber: ticketNumber,
    studentName: studentName,
    srCode: srCode,
    state: state ?? this.state,
    job: job,
    createdAt: createdAt,
  );
}

/// Why a request action failed — the screens turn these into copy.
enum RequestFailure {
  notSignedIn,
  fileTooLarge,
  fileTypeNotAllowed,
  invalidOptions,
  invalidPageRange,
  tooManyOpenRequests,
  tooManyOpenItemRequests,
  outOfStock,
  invalidItems,
  noSlotsAvailable,
  alreadyReserved,
  invalidStock,
  cannotDemoteSelf,
  notCancellable,
  notFound,
  notAllowed,
  network,
  unknown,
}

class RequestException implements Exception {
  const RequestException(this.failure, [this.detail]);

  final RequestFailure failure;

  /// Log detail; for [RequestFailure.outOfStock] it is the item's name.
  final String? detail;

  /// User-facing copy for toasts.
  String get message => switch (failure) {
    RequestFailure.notSignedIn => 'Sign in with your student account to do this.',
    RequestFailure.fileTooLarge => 'That file is over 20MB. Try a smaller file.',
    RequestFailure.fileTypeNotAllowed => 'Only PDF, Word, or image files can be printed.',
    RequestFailure.invalidOptions => 'Those print settings are no longer available. Please re-check them.',
    RequestFailure.invalidPageRange => 'Enter pages like 1-3, 5, 8-10.',
    RequestFailure.tooManyOpenRequests => 'You already have 5 print jobs waiting. Try again once one is done.',
    RequestFailure.tooManyOpenItemRequests =>
      'You already have 5 requests waiting. Try again once one is picked up.',
    RequestFailure.outOfStock => detail == null
        ? 'Sorry — an item just ran out. Please check the list again.'
        : 'Sorry — $detail just ran out. Remove it and try again.',
    RequestFailure.noSlotsAvailable => 'No open slots right now. Please check back later.',
    RequestFailure.alreadyReserved => 'You already have a slot reserved for this. Cancel it first to pick another.',
    RequestFailure.invalidStock => 'Available can’t be more than the total.',
    RequestFailure.cannotDemoteSelf => 'You can’t remove your own admin role.',
    RequestFailure.invalidItems => 'Some of those items can’t be requested any more. Please check the list again.',
    RequestFailure.notCancellable => 'This request can no longer be cancelled.',
    RequestFailure.notFound => 'That request could not be found.',
    RequestFailure.notAllowed => 'You don’t have permission to do that.',
    RequestFailure.network => 'No connection. Check your internet and try again.',
    RequestFailure.unknown => 'Something went wrong. Please try again.',
  };

  @override
  String toString() => 'RequestException($failure${detail == null ? '' : ': $detail'})';
}
