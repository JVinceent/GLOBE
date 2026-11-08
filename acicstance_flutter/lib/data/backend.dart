import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'fixture/fixture_catalog_repository.dart';
import 'fixture/fixture_points_repository.dart';
import 'fixture/fixture_request_repository.dart';
import 'repositories/catalog_repository.dart';
import 'repositories/points_repository.dart';
import 'repositories/request_repository.dart';

/// Which data source the app runs against, chosen at build time:
///
///   flutter run                                   # fixture (default, offline)
///   flutter run --dart-define=BACKEND=supabase    # Supabase (from B1)
///
/// Tests always use [Repositories.fixture] (CLAUDE.md rule 6).
enum BackendKind {
  fixture,
  supabase;

  static BackendKind fromEnvironment() {
    const raw = String.fromEnvironment('BACKEND', defaultValue: 'fixture');
    return BackendKind.values.firstWhere(
      (k) => k.name == raw,
      orElse: () => throw ArgumentError.value(
        raw,
        'BACKEND',
        'expected fixture or supabase',
      ),
    );
  }
}

/// Every repository the app uses, as one bundle — so `main.dart` and the
/// test harness provide them in exactly one place each.
class Repositories {
  const Repositories({required this.catalog, required this.points, required this.requests});

  final CatalogRepository catalog;
  final PointsRepository points;
  final RequestRepository requests;

  /// Local fixtures — no network.
  factory Repositories.fixture() => const Repositories(
    catalog: FixtureCatalogRepository(),
    points: FixturePointsRepository(),
    requests: FixtureRequestRepository(),
  );

  factory Repositories.fromEnvironment() =>
      switch (BackendKind.fromEnvironment()) {
        BackendKind.fixture => Repositories.fixture(),
        BackendKind.supabase => throw UnimplementedError(
          'Supabase repositories arrive in BACKEND.md Phase B1.',
        ),
      };

  /// Providers exposing each repository by its interface type, e.g.
  /// `context.read<CatalogRepository>()`.
  List<SingleChildWidget> get providers => [
    Provider<CatalogRepository>.value(value: catalog),
    Provider<PointsRepository>.value(value: points),
    Provider<RequestRepository>.value(value: requests),
  ];
}
