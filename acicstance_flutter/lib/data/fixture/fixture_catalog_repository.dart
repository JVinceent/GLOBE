import '../../models/models.dart';
import '../fixtures/events.dart' as events_fixture;
import '../fixtures/faqs.dart' as faqs_fixture;
import '../fixtures/services.dart' as services_fixture;
import '../repositories/catalog_repository.dart';

/// [CatalogRepository] over the local fixtures. Default for tests, goldens,
/// and offline demos (`--dart-define=BACKEND=fixture`, the default).
class FixtureCatalogRepository implements CatalogRepository {
  const FixtureCatalogRepository();

  @override
  Future<List<Service>> services() async => services_fixture.services;

  @override
  Future<List<EventItem>> events() async => events_fixture.events;

  @override
  Future<EventItem?> event(String id) async {
    for (final e in events_fixture.events) {
      if (e.id == id) return e;
    }
    return null;
  }

  @override
  Future<List<FaqEntry>> faqs() async => faqs_fixture.faqs;
}
