/// Status pill — the shared availability/status model used by inventory, tx
/// history, and elsewhere (`.inv-status` / `.tx-status` in the source).
/// Ported from acicstance-app's `app/data/types.ts`.
library;

enum StatusType { positive, attention, unavailable, informational }

class StatusPillData {
  const StatusPillData({required this.label, required this.type});

  final String label;
  final StatusType type;
}
