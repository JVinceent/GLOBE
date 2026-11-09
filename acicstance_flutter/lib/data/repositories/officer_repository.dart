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

  // --- console (B5) -------------------------------------------------------------

  /// Every active item with tracked stock, by category.
  Future<List<StockItem>> stockItems();

  /// Sets an item's stock. [total] null = no fixed total.
  Future<void> setStock(String itemId, {required int available, int? total});

  /// What slots can be added for (Printing, Binding, each tutoring subject).
  Future<List<SlotTarget>> slotTargets();

  /// Upcoming active slots, soonest first.
  Future<List<SlotInfo>> upcomingSlots();

  Future<void> addSlot(NewSlot slot);

  /// Removes an unbooked slot (it's hidden, not deleted).
  Future<void> removeSlot(String slotId);

  /// Members whose name or SR Code contains [query] (admins manage roles).
  Future<List<Member>> members(String query);

  /// Admins only (`set_user_role`); an admin can't demote themselves.
  Future<void> setRole(String userId, UserRole role);

  // --- console, part 2 ----------------------------------------------------------

  /// Cancels a student's request from the desk, e.g. a reservation whose slot
  /// can't run (`cancel_request` — frees the slot, returns reserved stock).
  Future<void> cancelRequest(String requestId);

  /// Every event, hidden ones included, in display order.
  Future<List<EventDraft>> consoleEvents();

  /// Creates ([EventDraft.id] null) or updates an event.
  Future<void> saveEvent(EventDraft event);

  Future<void> deleteEvent(String id);

  /// Every FAQ, hidden ones included, in display order.
  Future<List<FaqDraft>> consoleFaqs();

  Future<void> saveFaq(FaqDraft faq);

  Future<void> deleteFaq(String id);
}
