import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/data/backend.dart';
import 'package:acicstance_flutter/data/fixture/fixture_auth_repository.dart';
import 'package:acicstance_flutter/data/fixture/fixture_catalog_repository.dart';
import 'package:acicstance_flutter/data/fixture/fixture_config_repository.dart';
import 'package:acicstance_flutter/data/fixture/fixture_points_repository.dart';
import 'package:acicstance_flutter/data/fixture/fixture_referrals_repository.dart';
import 'package:acicstance_flutter/data/fixture/fixture_officer_repository.dart';
import 'package:acicstance_flutter/data/fixture/fixture_request_repository.dart';
import 'package:acicstance_flutter/data/repositories/config_repository.dart';
import 'package:acicstance_flutter/models/app_config.dart';
import 'package:acicstance_flutter/widgets/update_gate.dart';
import '../helpers/test_app.dart';

class _OfflineConfig implements ConfigRepository {
  @override
  Future<AppConfig> appConfig() async => throw Exception('offline');
}

Repositories _reposWith(ConfigRepository config) => Repositories(
      auth: FixtureAuthRepository(),
      config: config,
      catalog: const FixtureCatalogRepository(),
      points: const FixturePointsRepository(),
      referrals: const FixtureReferralsRepository(),
      requests: FixtureRequestRepository(),
      officer: FixtureOfficerRepository(),
    );

Future<void> _pumpGate(WidgetTester tester, ConfigRepository config, {String installed = '1.2.0'}) async {
  await tester.pumpWidget(testApp(
    UpdateGate(currentVersion: () async => installed, child: const Scaffold(body: Text('the app'))),
    repositories: _reposWith(config),

  ));
  await tester.pumpAndSettle();
}

void main() {
  group('compareVersions', () {
    test('numeric, not alphabetical', () => expect(compareVersions('1.10.0', '1.9.2'), greaterThan(0)));
    test('equal with missing parts', () => expect(compareVersions('1.2', '1.2.0'), 0));
    test('ignores build number', () => expect(compareVersions('1.2.0+14', '1.2.0'), 0));
    test('older is less', () => expect(compareVersions('1.0.9', '1.1.0'), lessThan(0)));
  });

  group('updateStatusFor', () {
    const config = AppConfig(latestVersion: '1.3.0', minSupportedVersion: '1.1.0');
    test('below minimum → required', () => expect(updateStatusFor('1.0.5', config), UpdateStatus.updateRequired));
    test('between → available', () => expect(updateStatusFor('1.2.0', config), UpdateStatus.updateAvailable));
    test('latest → up to date', () => expect(updateStatusFor('1.3.0', config), UpdateStatus.upToDate));
  });

  testWidgets('up to date: shows nothing over the app', (tester) async {
    await _pumpGate(tester, const FixtureConfigRepository(
      config: AppConfig(latestVersion: '1.2.0', minSupportedVersion: '1.0.0'),
    ));

    expect(find.text('the app'), findsOneWidget);
    expect(find.text('Update required'), findsNothing);
    expect(find.textContaining('is available'), findsNothing);
  });

  testWidgets('newer version: dismissible "available" card', (tester) async {
    await _pumpGate(tester, const FixtureConfigRepository(
      config: AppConfig(latestVersion: '1.3.0', minSupportedVersion: '1.0.0', downloadUrl: 'https://example.org/app.apk'),
    ));

    expect(find.text('Version 1.3.0 is available.'), findsOneWidget);
    expect(find.text('Update'), findsOneWidget);

    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();
    expect(find.textContaining('is available'), findsNothing);
  });

  testWidgets('below minimum: blocking "Update required" screen', (tester) async {
    await _pumpGate(tester, const FixtureConfigRepository(
      config: AppConfig(latestVersion: '2.0.0', minSupportedVersion: '2.0.0', downloadUrl: 'https://example.org/app.apk'),
    ));

    expect(find.text('Update required'), findsOneWidget);
    expect(find.text('Download update'), findsOneWidget);
    // The app underneath can't be used: the blocking screen covers it.
    await tester.tap(find.text('the app'), warnIfMissed: false);
    expect(find.text('Update required'), findsOneWidget);
  });

  testWidgets('maintenance message: dismissible notice', (tester) async {
    await _pumpGate(tester, const FixtureConfigRepository(
      config: AppConfig(latestVersion: '1.2.0', minSupportedVersion: '1.0.0', maintenanceMessage: 'Down Sat 8–10 AM'),
    ));

    expect(find.text('Down Sat 8–10 AM'), findsOneWidget);
    await tester.tap(find.byTooltip('Dismiss'));
    await tester.pumpAndSettle();
    expect(find.text('Down Sat 8–10 AM'), findsNothing);
  });

  testWidgets('offline: never blocks the app', (tester) async {
    await _pumpGate(tester, _OfflineConfig());

    expect(find.text('the app'), findsOneWidget);
    expect(find.text('Update required'), findsNothing);
  });
}
