/// Item requests (BACKEND.md B4): School Supplies, Hygiene, Reviewer Hub
/// carts and the Inventory Borrow / Request buttons all send the same thing —
/// a list of inventory items and quantities from one category. The server
/// reserves the stock and decides everything else (CLAUDE.md rule 3).
library;

import 'print_request.dart';
import 'queue.dart';

/// One line of a cart, as sent to `create_request`.
class ItemRequestLine {
  const ItemRequestLine({required this.itemId, required this.name, required this.qty});

  /// `inventory_items.id` (the item's name in fixture mode).
  final String itemId;

  /// For display only; the server uses [itemId].
  final String name;
  final int qty;
}

/// The server's answer to a submitted item request.
class ItemReceipt {
  const ItemReceipt({required this.requestId, required this.refCode});

  final String requestId;
  final String refCode;
}

/// One item in a request, as recorded at submit time.
class RequestItemLine {
  const RequestItemLine({required this.name, required this.qty, this.loan = false, this.itemId});

  /// `inventory_items.id`, for "Request again" (null in older fixtures).
  final String? itemId;
  final String name;
  final int qty;

  /// Borrowed (must come back) rather than given.
  final bool loan;

  /// "2 × Notebook"
  String get label => '$qty × $name';
}

/// An item request at the CICSSC Office (officer view).
///
/// Given items:    submitted → ready → completed (picked up).
/// Borrowed items: submitted → ready → in_progress (on loan) → completed
/// (returned). Mirrors `advance_request` (migration 0006).
class OfficerItemRequest {
  const OfficerItemRequest({
    required this.requestId,
    required this.refCode,
    required this.studentName,
    required this.categoryName,
    required this.state,
    required this.items,
    required this.createdAt,
    this.srCode,
    this.slotStart,
  });

  final String requestId;
  final String refCode;
  final String studentName;
  final String? srCode;
  final String categoryName;
  final RequestState state;
  final List<RequestItemLine> items;
  final DateTime createdAt;

  /// Set for a slot reservation (B4 part 2) — it has no items.
  final DateTime? slotStart;

  bool get isLoan => items.any((i) => i.loan);

  /// The desk's next step, or null when there is none. A reservation only
  /// completes (the student came).
  RequestState? get nextStep => switch (state) {
    RequestState.approved when slotStart != null => RequestState.completed,
    RequestState.submitted => RequestState.ready,
    RequestState.ready => isLoan ? RequestState.inProgress : RequestState.completed,
    RequestState.inProgress when isLoan => RequestState.completed,
    _ => null,
  };

  OfficerItemRequest copyWith({RequestState? state}) => OfficerItemRequest(
    requestId: requestId,
    refCode: refCode,
    studentName: studentName,
    srCode: srCode,
    categoryName: categoryName,
    state: state ?? this.state,
    items: items,
    createdAt: createdAt,
    slotStart: slotStart,
  );
}

/// The server's answer to a reservation: the slot it booked.
class SlotReservation {
  const SlotReservation({required this.requestId, required this.refCode, required this.startsAt});

  final String requestId;
  final String refCode;
  final DateTime startsAt;
}

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// "2:30 PM" today, otherwise "Nov 12, 2:30 PM".
String formatSlotTime(DateTime t, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final time = '$h:${t.minute.toString().padLeft(2, '0')} ${t.hour < 12 ? 'AM' : 'PM'}';
  final today = t.year == n.year && t.month == n.month && t.day == n.day;
  return today ? time : '${_months[t.month - 1]} ${t.day}, $time';
}

/// The student's stepper for an item request, derived from its status
/// (like [printStages]): Requested → Ready → Picked up, or for a borrow
/// Requested → Ready → On loan → Returned.
List<QueueStage> itemStages(RequestState state, {required bool loan}) {
  final labels = loan ? const ['Requested', 'Ready', 'On loan', 'Returned'] : const ['Requested', 'Ready', 'Picked up'];
  final current = switch (state) {
    RequestState.ready => 1,
    RequestState.inProgress => loan ? 2 : 1,
    RequestState.completed => labels.length, // everything done
    _ => 0,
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
