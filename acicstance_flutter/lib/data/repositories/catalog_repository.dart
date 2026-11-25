import '../../models/models.dart';

/// Read-only catalog: services, events, FAQs, inventory, print options and
/// the request-able resource lists.
///
/// Backed by `services`, `events`, `faqs`, `inventory_*`, `print_options`
/// tables in Supabase (BACKEND.md B2); officers edit them. Screens must
/// reach this data through here, never through `data/fixture_data/` directly
/// (CLAUDE.md rule 2).
abstract interface class CatalogRepository {
  /// All active services, in display order.
  Future<List<Service>> services();

  /// One service by id (e.g. `printing`), or null if it doesn't exist.
  Future<Service?> service(String id);

  /// Upcoming events, in display order.
  Future<List<EventItem>> events();

  /// One event by id, or null if it no longer exists.
  Future<EventItem?> event(String id);

  /// FAQ entries, in display order.
  Future<List<FaqEntry>> faqs();

  /// Inventory categories with their items, in display order.
  Future<List<InventoryCategory>> inventoryCategories();

  /// One inventory category by id, or null.
  Future<InventoryCategory?> inventoryCategory(String id);

  /// Emits whenever inventory changes server-side (stock, status, items),
  /// so open screens can reload. Realtime in Supabase; never emits in
  /// fixture mode.
  Stream<void> inventoryChanges();

  /// Free Printing's selectable options and their prices.
  Future<PrintOptions> printOptions();

  /// School Supplies items for one mode (granting or borrowing). Since B4
  /// these are the inventory's own rows (`supplies-granting` / `borrowing`),
  /// so stock is the same number everywhere; [inventoryChanges] fires when
  /// it moves.
  Future<List<SchoolSupplyItem>> schoolSupplies(SchoolSuppliesMode mode);

  /// Hygiene Essentials items (inventory `hygiene-granting`).
  Future<List<ResourceItem>> hygieneItems();

  /// Reviewer Hub items (inventory `reviewer` rows on the request list).
  Future<List<ResourceItem>> reviewerItems();
}
