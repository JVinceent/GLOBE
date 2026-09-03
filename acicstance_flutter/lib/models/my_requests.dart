/// "My Requests" — the four categories surfaced by the Activity screen's
/// My Requests quick-actions grid (Request Status / In Progress / To
/// Receive / To Rate). Front-end fixture data only, mirroring the shape
/// used elsewhere for Transaction History and the Active Request queue
/// ticket. Deliberately disjoint from those: nothing here duplicates the
/// Active Request (queue.dart's QueueTicket) or a past Activity History
/// entry (transactions.dart's Transaction).
library;

/// Request Status tab — requests still awaiting approval/review.
enum ApprovalStatus { pending, approved, rejected }

class RequestStatusItem {
  const RequestStatusItem({
    required this.id,
    required this.serviceName,
    required this.date,
    required this.status,
  });

  final String id;
  final String serviceName;
  final String date;
  final ApprovalStatus status;
}

/// In Progress tab — additional ongoing requests, NOT the Active Request
/// already shown at the top of the Activity screen.
class InProgressItem {
  const InProgressItem({
    required this.id,
    required this.serviceName,
    required this.ticketNumber,
    required this.stageLabel,
  });

  final String id;
  final String serviceName;
  final String ticketNumber;
  final String stageLabel;
}

/// To Receive tab — completed requests ready for pickup/claim.
class ToReceiveItem {
  const ToReceiveItem({
    required this.id,
    required this.serviceName,
    required this.txnId,
    required this.readySince,
    required this.pickupLocation,
  });

  final String id;
  final String serviceName;
  final String txnId;
  final String readySince;
  final String pickupLocation;
}

/// To Rate tab — completed services the student hasn't rated yet.
class ToRateItem {
  const ToRateItem({
    required this.id,
    required this.serviceName,
    required this.txnId,
    required this.completedDate,
  });

  final String id;
  final String serviceName;
  final String txnId;
  final String completedDate;
}