import '../../models/models.dart';
import '../../state/toast_store.dart';

/// Ports `invPerformAction()`'s message map (~line 3452 of INDEX.HTML)
/// verbatim, via acicstance-app's `app/screens/ItemDetail.tsx`.
///
/// Since B4 Item Detail sends the real thing first and shows this copy on
/// success: Borrow / Request (item request), Reserve* (slot), Join Queue /
/// Notify Me (watch). `access` / `receive` stay stubs (CLAUDE.md rule 1);
/// Request Support waits for the Academic Contest form.
String inventoryActionMessage(InventoryAction action, String name, {String? slotTime}) {
  switch (action) {
    case InventoryAction.borrow:
      return 'Borrow request sent for $name — pick it up at the CICS help desk.';
    case InventoryAction.request:
      return "Request sent for $name — you'll be notified once it's ready for pickup.";
    case InventoryAction.reserve:
      return "$name reserved — you'll get a reminder before your slot.";
    case InventoryAction.reservePrintingSlot:
      return 'Printing slot reserved — see you at ${slotTime ?? '2:30 PM'}.';
    case InventoryAction.reserveBindingSlot:
      return 'Binding slot reserved — bring your printed manuscript.';
    case InventoryAction.reserveTutoringSlot:
      return "Tutoring slot reserved — a volunteer tutor will confirm shortly.";
    case InventoryAction.joinQueue:
      return "Added to the queue for $name — you'll be notified when a slot opens.";
    case InventoryAction.notifyMe:
      return "You'll be notified when $name is available again.";
    case InventoryAction.requestSupport:
      return 'Contest support request sent — the CICS Student Council will follow up.';
    case InventoryAction.receive:
      // The source's ACTION_MESSAGES map has no 'Receive' entry — it falls
      // through to the same generic fallback as any unmapped action
      // (`${item.action} — this screen isn’t built yet.`), preserved here.
      return "Receive — this screen isn’t built yet.";
    case InventoryAction.access:
      return "Opening $name — this screen isn't built yet.";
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

/// Shows the prototype toast for [item]'s action — mirrors the source's
/// `performAction()` (always type `'success'`).
void performInventoryAction(ToastStore toastStore, InventoryItem item) {
  toastStore.show(inventoryActionMessage(item.action, item.name), ToastType.success);
}
