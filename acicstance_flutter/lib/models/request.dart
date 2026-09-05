/// Requests — the generic shape of a prototype-simulated borrow/request/
/// reserve action (what `invPerformAction()` would log if the prototype
/// persisted state). Front-end only: submitting one never talks to a backend
/// (Migration.md Phase 10/11/12). Ported from acicstance-app's
/// `app/data/types.ts`.
library;

import 'inventory.dart';

enum RequestStatus { completed, queue, pending, cancelled }

class RequestRecord {
  const RequestRecord({
    required this.id,
    required this.itemName,
    this.categoryId,
    required this.action,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String itemName;
  final String? categoryId;
  final InventoryAction action;
  final RequestStatus status;
  final String createdAt;
}
