import '../../models/models.dart';
import '../../state/toast_store.dart';

/// Ports `invPerformAction()`'s message map (~line 3452 of INDEX.HTML)
/// verbatim, via acicstance-app's `app/screens/ItemDetail.tsx`. Every
/// current action still just shows a prototype toast, never a real
/// transaction, queue, reservation, or notification — Migration.md's
/// critical distinction for the generic `access` stub applies to every
/// entry here, not just that one: none of these destinations exist yet.
String _actionMessage(InventoryAction action, String name) {
  switch (action) {
    case InventoryAction.borrow:
      return 'Borrow request sent for $name — pick it up at the CICS help desk.';
    case InventoryAction.request:
      return "Request sent for $name — you'll be notified once it's ready for pickup.";
    case InventoryAction.reserve:
      return "$name reserved — you'll get a reminder before your slot.";
    case InventoryAction.reservePrintingSlot:
      return 'Printing slot reserved — see you at 2:30 PM.';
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

/// Shows the prototype toast for [item]'s action — mirrors the source's
/// `performAction()` (always type `'success'`).
void performInventoryAction(ToastStore toastStore, InventoryItem item) {
  toastStore.show(_actionMessage(item.action, item.name), ToastType.success);
}
