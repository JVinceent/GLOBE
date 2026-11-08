import '../../models/models.dart';

/// Officer-only actions (role-gated server-side by `is_officer()`; the app
/// only hides the entry point). B3 added the print desk, B4 the item desk;
/// the full officer console is B5.
abstract interface class OfficerRepository {
  /// Open print jobs (queued, printing, ready), oldest queue number first.
  Future<List<OfficerPrintJob>> printQueue();

  /// Open item requests (new, ready for pickup, on loan), oldest first (B4).
  Future<List<OfficerItemRequest>> itemRequests();

  /// Moves a request one step (`advance_request`). Completing it awards the
  /// student's points server-side.
  Future<void> advance(String requestId, RequestState to);

  /// A short-lived link to open the student's file.
  Future<Uri> fileUrl(OfficerPrintJob job);

  /// Fires when any request changes, so the queue stays live.
  Stream<void> changes();
}
