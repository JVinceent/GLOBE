import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:acicstance_flutter/data/fixture_data/services.dart' as services_fixture;
import 'package:acicstance_flutter/main.dart';
import 'package:acicstance_flutter/router/app_router.dart';
import 'package:acicstance_flutter/screens/home_screen.dart';
import 'package:acicstance_flutter/screens/printing_screen.dart';
import 'package:acicstance_flutter/screens/services_directory_screen.dart';
import 'package:acicstance_flutter/screens/splash_screen.dart';
import 'package:acicstance_flutter/widgets/app_toast.dart';

/// Behavioral parity for Services Directory against acicstance-app's
/// `app/screens/ServicesDirectory.tsx`: every service listed is the same
/// fixture Home's carousel already reads, tapping a routed service reaches
/// the SAME destination [openService] would resolve from Home (Migration.md
/// Phase 8's shared-destination requirement — no separate copy of the
/// routing logic), and the one unrouted service (tutoring) shows the
/// documented stub toast rather than a real destination.
void main() {
  testWidgets('lists every service by name and description', (tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    // Splash's element deactivates once we navigate away from it — grab a
    // fresh context from HomeScreen (currently live) before the second
    // navigation, rather than reusing the stale Splash one.
    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).push(AppRoutes.servicesDirectory);
    await tester.pumpAndSettle();

    for (final service in services_fixture.services) {
      expect(find.text(service.name), findsOneWidget);
      expect(find.text(service.desc), findsOneWidget);
    }
  });

  testWidgets('tapping the Back button pops back to Home', (tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    // Splash's element deactivates once we navigate away from it — grab a
    // fresh context from HomeScreen (currently live) before the second
    // navigation, rather than reusing the stale Splash one.
    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).push(AppRoutes.servicesDirectory);
    await tester.pumpAndSettle();
    expect(find.byType(ServicesDirectoryScreen), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Back to Home'));
    await tester.pumpAndSettle();

    expect(find.byType(ServicesDirectoryScreen), findsNothing);
  });

  testWidgets('tapping a routed service reaches the same destination as the Home carousel', (tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    // Splash's element deactivates once we navigate away from it — grab a
    // fresh context from HomeScreen (currently live) before the second
    // navigation, rather than reusing the stale Splash one.
    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).push(AppRoutes.servicesDirectory);
    await tester.pumpAndSettle();

    // "Free Printing" (index 0) resolves through the same openService()
    // helper as Home's carousel, reaching the real PrintingScreen (Phase 11)
    // — confirming that type proves it's the correct route target, not a
    // guess about which screen happened to render. Not asserting absence of
    // "Free Printing" here: it's a context.push, so the ServicesDirectory
    // row stays in the tree underneath (just not visible) — find.text isn't
    // viewport-aware, so it's still "found" (same lesson as
    // rewards_screen_test.dart's scroll-position fix).
    await tester.tap(find.text('Free Printing'));
    await tester.pumpAndSettle();

    expect(find.byType(PrintingScreen), findsOneWidget);
  });

  testWidgets('tapping the unrouted service (tutoring) shows the documented stub toast', (tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    // Splash's element deactivates once we navigate away from it — grab a
    // fresh context from HomeScreen (currently live) before the second
    // navigation, rather than reusing the stale Splash one.
    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).push(AppRoutes.servicesDirectory);
    await tester.pumpAndSettle();

    final tutoring = services_fixture.services.firstWhere((s) => s.route == null);
    expect(tutoring.id, 'tutoring'); // documents which fixture entry this covers

    await tester.ensureVisible(find.text(tutoring.name));
    await tester.pumpAndSettle();
    await tester.tap(find.text(tutoring.name));
    await tester.pump();
    // Advance partway into AppToast's ~320ms enter tween — see
    // inbox_screen_test.dart's doc comment for why not pumpAndSettle.
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('${tutoring.name}— this screen isn’t built yet.'), findsOneWidget);
    expect(find.byType(AppToast), findsOneWidget);
  });

  testWidgets('category filter chips narrow the displayed services', (tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();
    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).push(AppRoutes.servicesDirectory);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Borrowing'));
    await tester.pumpAndSettle();
    expect(find.text('School Supplies'), findsOneWidget);
    expect(find.text('Reviewer Hub'), findsOneWidget);
    expect(find.text('Free Printing'), findsNothing);

    await tester.tap(find.text('Grants'));
    await tester.pumpAndSettle();
    expect(find.text('Academic Contest Support'), findsOneWidget);
    expect(find.text('Hygiene Kits'), findsNothing);

    await tester.tap(find.text('Popular'));
    await tester.pumpAndSettle();
    expect(find.text('Free Printing'), findsOneWidget);
    expect(find.text('School Supplies'), findsOneWidget);
    expect(find.text('Hygiene Kits'), findsOneWidget);
  });

  testWidgets('nav bar search button reveals search field and filters services', (tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();
    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).push(AppRoutes.servicesDirectory);
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Search services'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'hygiene');
    await tester.pumpAndSettle();

    expect(find.text('Hygiene Kits'), findsOneWidget);
    expect(find.text('Free Printing'), findsNothing);
  });
}
