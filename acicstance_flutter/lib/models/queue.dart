/// Transactions (Phase 5 — Notifications / Transaction History) and the "Now
/// Serving" queue ticket + progress tracker. Ported from acicstance-app's
/// `app/data/types.ts`.
library;

import 'request.dart';

class Transaction {
  const Transaction({
    required this.id,
    required this.name,
    required this.date,
    required this.pts,
    required this.status,
    required this.label,
  });

  final String id;
  final String name;
  final String date;
  final String pts;
  final RequestStatus status;
  final String label;
}

enum QueueStageState { done, active, pending }

class QueueStage {
  const QueueStage({required this.label, required this.state});

  final String label;
  final QueueStageState state;
}

class QueueTicket {
  const QueueTicket({
    required this.serviceName,
    required this.nowServingNumber,
    required this.myTicketNumber,
    required this.aheadCount,
    required this.waitMinutesLabel,
    required this.stages,
    this.requestId,
    this.canCancel = true,
  });

  /// The request/service this ticket is for (e.g. "Free Printing") — shown
  /// as the Active Request card's title.
  final String serviceName;
  final String nowServingNumber;
  final String myTicketNumber;
  final int aheadCount;
  final String waitMinutesLabel;
  final List<QueueStage> stages;

  /// The request behind this ticket — opens View Request and is what Cancel
  /// cancels.
  final String? requestId;

  /// Students may cancel only before printing starts (`cancel_request`).
  final bool canCancel;
}