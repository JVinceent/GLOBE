import '../../models/models.dart';

/// The signed-in student's requests across every service: the active
/// queue ticket, the My Requests tabs, and past activity.
///
/// In Supabase every one of these is a filter over the single `requests`
/// table (BACKEND.md §3.3). Read-only for now — submit/cancel arrive with
/// B3/B4, and the current submit flows stay simulated until then.
abstract interface class RequestRepository {
  /// The request currently in the queue (Inbox's Active Request card), or
  /// null when the student has nothing queued.
  Future<QueueTicket?> activeTicket();

  /// Requests waiting for officer approval, or approved/rejected
  /// (`submitted` / `approved` / `rejected`).
  Future<List<RequestStatusItem>> requestStatus();

  /// Requests being worked on (`queued` / `in_progress`), excluding the
  /// active ticket.
  Future<List<InProgressItem>> inProgress();

  /// Requests ready for pickup (`ready`).
  Future<List<ToReceiveItem>> toReceive();

  /// Completed requests not yet rated.
  Future<List<ToRateItem>> toRate();

  /// All past activity, most recent first.
  Future<List<Transaction>> history();
}
