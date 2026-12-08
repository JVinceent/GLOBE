import '../../models/models.dart';

/// Result details for inventory requests, reservations and availability watches.
String inventoryActionMessage(InventoryAction action, String name, {String? slotTime}) {
  switch (action) {
    case InventoryAction.borrow:
      return 'Pick up $name at the CICSSC Office.';
    case InventoryAction.request:
      return 'You’ll be notified when $name is ready for pickup.';
    case InventoryAction.reserve:
      return slotTime == null ? 'Your reservation is for $name.' : 'Your reservation for $name starts at $slotTime.';
    case InventoryAction.reservePrintingSlot:
      return slotTime == null ? 'Your printing slot is booked.' : 'Your printing slot starts at $slotTime.';
    case InventoryAction.reserveBindingSlot:
      return 'Bring your printed manuscript to your binding slot.';
    case InventoryAction.reserveTutoringSlot:
      return slotTime == null ? 'Your tutoring slot is booked.' : 'Your tutoring slot starts at $slotTime.';
    case InventoryAction.joinQueue:
    case InventoryAction.notifyMe:
      return 'Your interest in $name has been recorded.';
    case InventoryAction.requestSupport:
    case InventoryAction.receive:
    case InventoryAction.access:
      return 'This action isn’t available for $name yet.';
  }
}

/// Actions that send a real item request (B4).
bool isItemRequestAction(InventoryAction action) =>
    action == InventoryAction.borrow || action == InventoryAction.request;

/// Actions that book a slot (B4 part 2).
bool isReserveAction(InventoryAction action) => const {
      InventoryAction.reserve,
      InventoryAction.reservePrintingSlot,
      InventoryAction.reserveBindingSlot,
      InventoryAction.reserveTutoringSlot,
    }.contains(action);

/// Actions that record a watch (B4 part 2; the notification comes in B7).
bool isWatchAction(InventoryAction action) =>
    action == InventoryAction.notifyMe || action == InventoryAction.joinQueue;
