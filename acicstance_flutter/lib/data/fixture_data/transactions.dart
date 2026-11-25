import '../../models/models.dart';

/// Ported from `txDefault` + `txMore` in INDEX.HTML, since consolidated
/// into one list — the Activity screen's inline card now filters this down
/// to Completed/Cancelled only, and "View All" pushes to a dedicated
/// screen (Filter: All/Completed/Cancelled) instead of expanding in place.
final List<Transaction> allTransactions = [
  const Transaction(id: 'TXN-0512', name: 'Free Printing', date: 'Dec 15', pts: '15 pts', status: RequestStatus.completed, label: 'Completed'),
  const Transaction(id: 'TXN-0511', name: 'Hygiene Kits', date: 'Dec 14', pts: '20 pts', status: RequestStatus.queue, label: 'In Queue'),
  const Transaction(id: 'TXN-0510', name: 'School Supplies', date: 'Dec 12', pts: '10 pts', status: RequestStatus.cancelled, label: 'Cancelled'),
  const Transaction(id: 'TXN-0509', name: 'Free Printing', date: 'Dec 10', pts: '15 pts', status: RequestStatus.completed, label: 'Completed'),
  const Transaction(id: 'TXN-0508', name: 'Reviewer Hub', date: 'Dec 08', pts: '5 pts', status: RequestStatus.completed, label: 'Completed'),
  const Transaction(id: 'TXN-0507', name: 'DRRM-related Assistance', date: 'Dec 05', pts: '0 pts', status: RequestStatus.completed, label: 'Completed'),
];

/// Ported from the "Now Serving" card + progress tracker in INDEX.HTML.
final QueueTicket queueTicket = QueueTicket(
  requestId: 'TXN-0516',
  serviceName: 'Free Printing',
  nowServingNumber: '#24-01047',
  myTicketNumber: '#24-01059',
  aheadCount: 3,
  waitMinutesLabel: '~18 min wait',
  stages: const [
    QueueStage(label: 'Uploaded', state: QueueStageState.done),
    QueueStage(label: 'Queued', state: QueueStageState.active),
    QueueStage(label: 'Printing', state: QueueStageState.pending),
    QueueStage(label: 'Ready', state: QueueStageState.pending),
  ],
);