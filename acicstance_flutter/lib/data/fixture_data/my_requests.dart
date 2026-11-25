import '../../models/my_requests.dart';
import '../../models/queue.dart';

/// Ported alongside `transactions.dart` — fixture data for the Activity
/// screen's "My Requests" quick-actions grid. Kept disjoint by design: no
/// id/ticket here duplicates one already shown in `queueTicket` (the
/// Active Request) or `txDefault`/`txMore` (Activity History, past
/// transactions only).

final List<RequestStatusItem> requestStatusItems = [
  const RequestStatusItem(id: 'REQ-0231', serviceName: 'Reviewer Hub Access', date: 'Dec 16', status: ApprovalStatus.pending),
  const RequestStatusItem(id: 'REQ-0229', serviceName: 'DRRM-related Assistance', date: 'Dec 13', status: ApprovalStatus.approved),
  const RequestStatusItem(id: 'REQ-0226', serviceName: 'Academic Contest Support', date: 'Dec 09', status: ApprovalStatus.rejected),
];

/// Deliberately does NOT include "Free Printing" (queueTicket.serviceName)
/// — that's the Active Request, already shown at the top of the Activity
/// screen, so it must never also appear here.
final List<InProgressItem> inProgressItems = [
  InProgressItem(
    id: 'TXN-0515',
    serviceName: 'Thesis Binding',
    date: 'Dec 16, 2024',
    detailLine: 'Soft cover \u00b7 120 pages',
    aheadCount: 5,
    stages: const [
      QueueStage(label: 'Uploaded', state: QueueStageState.done),
      QueueStage(label: 'Queued', state: QueueStageState.done),
      QueueStage(label: 'Printing', state: QueueStageState.active),
      QueueStage(label: 'Ready', state: QueueStageState.pending),
    ],
  ),
  InProgressItem(
    id: 'TXN-0513',
    serviceName: 'School Supplies',
    date: 'Dec 15, 2024',
    detailLine: 'Processing request',
    aheadCount: 2,
    stages: const [
      QueueStage(label: 'Uploaded', state: QueueStageState.done),
      QueueStage(label: 'Queued', state: QueueStageState.active),
      QueueStage(label: 'Printing', state: QueueStageState.pending),
      QueueStage(label: 'Ready', state: QueueStageState.pending),
    ],
  ),
];

final List<ToReceiveItem> toReceiveItems = [
  const ToReceiveItem(
    id: 'TXN-0509',
    serviceName: 'Free Printing',
    txnId: 'TXN-0509',
    readySince: 'Ready since Dec 10',
    pickupLocation: 'CICSSC Office, Ground Floor, Left Wing',
  ),
];

final List<ToRateItem> toRateItems = [
  const ToRateItem(id: 'TXN-0508', serviceName: 'Reviewer Hub', txnId: 'TXN-0508', completedDate: 'Dec 08'),
];