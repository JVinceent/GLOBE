import '../../models/models.dart';

/// The signed-in student's requests across every service: the active
/// queue ticket, the My Requests tabs, and past activity.
///
/// In Supabase every one of these is a filter over the single `requests`
/// table (BACKEND.md §3.3). Printing (B3) and item requests (B4) submit
/// and cancel for real.
///
/// Actions throw [RequestException] with a [RequestFailure] the screens turn
/// into copy.
abstract interface class RequestRepository {
  /// The print job currently in the queue (Inbox's Active Request card), or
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

  /// One of the student's requests (View Request), or null if not found.
  Future<RequestDetail?> request(String id);

  /// Uploads the file and submits it for printing. The server decides the
  /// price, queue number and reference code (CLAUDE.md rule 3).
  Future<PrintReceipt> submitPrint(PrintSubmission submission);

  /// Requests items from one inventory category — a School Supplies /
  /// Hygiene / Reviewer Hub cart, or one Inventory item. The server checks
  /// and reserves the stock (B4).
  Future<ItemReceipt> submitItems(List<ItemRequestLine> lines);

  /// Books the earliest open slot (B4 part 2): Printing / Binding Slots by
  /// [categoryId], a tutoring subject by [itemId] too.
  Future<SlotReservation> reserveSlot({required String categoryId, String? itemId});

  /// "Notify Me" / "Join Queue": remember the student wants this item. The
  /// notification itself comes in B7.
  Future<void> watchItem(String itemId);

  /// Cancels one of the student's requests (only before work starts).
  Future<void> cancel(String requestId);

  /// Fires whenever the student's requests or the queue move — screens
  /// reload quietly on it (Inbox, View Request). Empty for fixtures that
  /// never change on their own.
  Stream<void> changes();
}
