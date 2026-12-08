import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;

import 'fixture/fixture_auth_repository.dart';
import 'fixture/fixture_catalog_repository.dart';
import 'fixture/fixture_config_repository.dart';
import 'fixture/fixture_officer_repository.dart';
import 'fixture/fixture_points_repository.dart';
import 'fixture/fixture_referrals_repository.dart';
import 'fixture/fixture_request_repository.dart';
import 'repositories/auth_repository.dart';
import 'repositories/catalog_repository.dart';
import 'repositories/config_repository.dart';
import 'repositories/officer_repository.dart';
import 'repositories/points_repository.dart';
import 'repositories/referrals_repository.dart';
import 'repositories/request_repository.dart';
import 'supabase/supabase_auth_repository.dart';
import 'supabase/supabase_catalog_repository.dart';
import 'supabase/supabase_config_repository.dart';
import 'supabase/supabase_officer_repository.dart';
import 'supabase/supabase_points_repository.dart';
import 'supabase/supabase_referrals_repository.dart';
import 'supabase/supabase_request_repository.dart';

/// Which data source the app runs against, chosen at build time:
///
///   flutter run                                        # fixture (default, offline)
///   flutter run --dart-define-from-file=env/dev.json   # Supabase (see env/example.json)
///
/// Tests always use [Repositories.fixture] (CLAUDE.md rule 6).
enum BackendKind {
  fixture,
  supabase;

  static BackendKind fromEnvironment() {
    const raw = String.fromEnvironment('BACKEND', defaultValue: 'fixture');
    return BackendKind.values.firstWhere(
      (k) => k.name == raw,
      orElse: () => throw ArgumentError.value(raw, 'BACKEND', 'expected fixture or supabase'),
    );
  }
}

/// Every repository the app uses, as one bundle — so `main.dart` and the
/// test harness provide them in exactly one place each.
class Repositories {
  const Repositories({
    required this.auth,
    required this.config,
    required this.catalog,
    required this.points,
    required this.referrals,
    required this.requests,
    required this.officer,
  });

  final AuthRepository auth;
  final ConfigRepository config;
  final CatalogRepository catalog;
  final PointsRepository points;
  final ReferralsRepository referrals;
  final RequestRepository requests;
  final OfficerRepository officer;

  /// Local fixtures — no network.
  factory Repositories.fixture() => Repositories(
    auth: FixtureAuthRepository(),
    config: const FixtureConfigRepository(),
    catalog: const FixtureCatalogRepository(),
    points: const FixturePointsRepository(),
    referrals: const FixtureReferralsRepository(),
    requests: FixtureRequestRepository(),
    officer: FixtureOfficerRepository(),
  );

  /// Builds the repositories for the build-time [BackendKind]. For Supabase
  /// this initializes the client (which restores any persisted session), so
  /// call it once in `main()` before `runApp`.
  ///
  /// Live on Supabase: auth, app config (B1), catalog (B2), requests,
  /// officer queue and points read-side (B3). School Supplies / Hygiene /
  /// Reviewer submits are still simulated until B4 — see BACKEND.md.
  static Future<Repositories> initialize() async {
    switch (BackendKind.fromEnvironment()) {
      case BackendKind.fixture:
        return Repositories.fixture();
      case BackendKind.supabase:
        const url = String.fromEnvironment('SUPABASE_URL');
        const key = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
        if (url.isEmpty || key.isEmpty) {
          throw StateError(
            'BACKEND=supabase needs SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY — '
            'run with --dart-define-from-file=env/dev.json (copy env/example.json).',
          );
        }
        await Supabase.initialize(url: url, publishableKey: key);
        final client = Supabase.instance.client;
        return Repositories(
          auth: SupabaseAuthRepository(
            client,
            googleWebClientId: const String.fromEnvironment('GOOGLE_WEB_CLIENT_ID'),
          ),
          config: SupabaseConfigRepository(client),
          catalog: SupabaseCatalogRepository(client),
          points: SupabasePointsRepository(client),
          referrals: SupabaseReferralsRepository(client),
          requests: SupabaseRequestRepository(client),
          officer: SupabaseOfficerRepository(client),
        );
    }
  }

  /// Providers exposing each repository by its interface type, e.g.
  /// `context.read<CatalogRepository>()`.
  List<SingleChildWidget> get providers => [
    Provider<AuthRepository>.value(value: auth),
    Provider<ConfigRepository>.value(value: config),
    Provider<CatalogRepository>.value(value: catalog),
    Provider<PointsRepository>.value(value: points),
    Provider<ReferralsRepository>.value(value: referrals),
    Provider<RequestRepository>.value(value: requests),
    Provider<OfficerRepository>.value(value: officer),
  ];
}
