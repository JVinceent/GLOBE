import '../../models/my_requests.dart';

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

final List<InProgressItem> inProgressItems = [
  const InProgressItem(id: 'TXN-0515', serviceName: 'Hygiene Kits', ticketNumber: '#24-01052', stageLabel: 'Preparing'),
  const InProgressItem(id: 'TXN-0513', serviceName: 'School Supplies', ticketNumber: '#24-01049', stageLabel: 'Packing'),
];

final List<ToReceiveItem> toReceiveItems = [
  const ToReceiveItem(
    id: 'TXN-0509',
    serviceName: 'Free Printing',
    txnId: 'TXN-0509',
    readySince: 'Ready since Dec 10',
    pickupLocation: 'aCICST Office, 2nd Floor',
  ),
];

final List<ToRateItem> toRateItems = [
  const ToRateItem(id: 'TXN-0508', serviceName: 'Reviewer Hub', txnId: 'TXN-0508', completedDate: 'Dec 08'),
];