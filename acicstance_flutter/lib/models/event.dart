/// Events (Phase 15 — "Check This Out" + Events List/Detail). Ported from
/// acicstance-app's `app/data/types.ts`.
library;

class EventItem {
  const EventItem({
    required this.id,
    required this.badge,
    required this.name,
    required this.desc,
    required this.date,
    required this.time,
    required this.location,
    this.imageAsset,
    this.source,
  });

  final String id;
  final String badge;
  final String name;
  final String desc;
  final String date;
  final String time;
  final String location;

  /// Local asset path (see assets/events).
  final String? imageAsset;

  /// Attribution / issuing body (e.g. BatStateU Official Advisory). Optional so
  /// backend rows without a source column omit the row cleanly.
  final String? source;
}
