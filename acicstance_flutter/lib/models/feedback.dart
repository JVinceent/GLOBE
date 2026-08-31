/// Feedback & Referral (Phase 16). Concern type routes to a CICS office —
/// see `concernOffices` in the source. Ported from acicstance-app's
/// `app/data/types.ts`.
library;

enum ConcernType { service, drrm, facility, other }

class ConcernTypeOption {
  const ConcernTypeOption({required this.value, required this.label, required this.officeLabel});

  final ConcernType value;
  final String label;
  final String officeLabel;
}

class FeedbackSubmission {
  const FeedbackSubmission({
    required this.type,
    required this.description,
    this.contact,
    required this.referenceNumber,
  });

  final ConcernType type;
  final String description;
  final String? contact;
  final String referenceNumber;
}
