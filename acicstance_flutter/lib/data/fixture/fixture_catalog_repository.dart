import '../../models/models.dart';
import '../fixture_data/events.dart' as events_fixture;
import '../fixture_data/faqs.dart' as faqs_fixture;
import '../fixture_data/hygiene.dart' as hygiene_fixture;
import '../fixture_data/inventory.dart' as inventory_fixture;
import '../fixture_data/printing.dart' as printing_fixture;
import '../fixture_data/reviewer_hub.dart' as reviewer_fixture;
import '../fixture_data/school_supplies.dart' as supplies_fixture;
import '../fixture_data/services.dart' as services_fixture;
import '../repositories/catalog_repository.dart';

/// [CatalogRepository] over the local fixtures. Default for tests, goldens,
/// and offline demos (`--dart-define=BACKEND=fixture`, the default).
class FixtureCatalogRepository implements CatalogRepository {
  const FixtureCatalogRepository();

  @override
  Future<List<Service>> services() async => services_fixture.services;

  @override
  Future<Service?> service(String id) async => _byId(services_fixture.services, (s) => s.id, id);

  @override
  Future<List<EventItem>> events() async => events_fixture.events;

  @override
  Future<EventItem?> event(String id) async => _byId(events_fixture.events, (e) => e.id, id);

  @override
  Future<List<FaqEntry>> faqs() async => faqs_fixture.faqs;

  @override
  Future<List<InventoryCategory>> inventoryCategories() async => inventory_fixture.inventoryCategories;

  @override
  Future<InventoryCategory?> inventoryCategory(String id) async =>
      _byId(inventory_fixture.inventoryCategories, (c) => c.id, id);

  @override
  Stream<void> inventoryChanges() => const Stream.empty();

  @override
  Future<PrintOptions> printOptions() async => PrintOptions(
        paperTypes: printing_fixture.paperTypes,
        qualities: printing_fixture.qualities,
        arrangements: printing_fixture.arrangements,
        colorTypes: printing_fixture.colorTypes,
        pagesOptions: printing_fixture.pagesOptions,
      );

  @override
  Future<List<SchoolSupplyItem>> schoolSupplies(SchoolSuppliesMode mode) async => switch (mode) {
        SchoolSuppliesMode.granting => supplies_fixture.ssGrantingItems,
        SchoolSuppliesMode.borrowing => supplies_fixture.ssBorrowingItems,
      };

  @override
  Future<List<ResourceItem>> hygieneItems() async => hygiene_fixture.hgItems;

  @override
  Future<List<ResourceItem>> reviewerItems() async => reviewer_fixture.rhItems;

  static T? _byId<T>(List<T> items, String Function(T) idOf, String id) {
    for (final item in items) {
      if (idOf(item) == id) return item;
    }
    return null;
  }
}
