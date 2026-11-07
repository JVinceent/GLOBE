import '../../models/models.dart';

/// Read-only catalog content: services, events, FAQs (more — inventory,
/// print options, resource items — are added as their screens migrate).
///
/// Backed by `services`, `events`, `faqs` tables in Supabase (BACKEND.md
/// B2); officers edit them. Screens must reach this data through here,
/// never through `data/fixtures/` directly (CLAUDE.md rule 2).
abstract interface class CatalogRepository {
  /// All active services, in display order. The order is also the Home
  /// carousel's index contract (see `router/open_service.dart`).
  Future<List<Service>> services();

  /// Upcoming events, in display order.
  Future<List<EventItem>> events();

  /// One event by id, or null if it no longer exists.
  Future<EventItem?> event(String id);

  /// FAQ entries, in display order.
  Future<List<FaqEntry>> faqs();
}
