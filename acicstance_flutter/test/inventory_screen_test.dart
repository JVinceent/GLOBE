import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:acicstance_flutter/data/fixture_data/inventory.dart' as inventory_fixture;
import 'package:acicstance_flutter/main.dart';
import 'package:acicstance_flutter/router/app_router.dart';
import 'package:acicstance_flutter/screens/academic_contest_screen.dart';
import 'package:acicstance_flutter/screens/category_detail_screen.dart';
import 'package:acicstance_flutter/screens/drrm_screen.dart';
import 'package:acicstance_flutter/screens/home_screen.dart';
import 'package:acicstance_flutter/screens/hygiene_screen.dart';
import 'package:acicstance_flutter/screens/inventory_screen.dart';
import 'package:acicstance_flutter/screens/reviewer_hub_screen.dart';
import 'package:acicstance_flutter/screens/splash_screen.dart';

/// Behavioral parity for Inventory against acicstance-app's
/// `app/screens/Inventory.tsx`: every category in the fixture renders with
/// its name and status label, the Back button pops back to Home, a generic
/// category opens Category Detail with its own id (Phase 10, now a real
/// screen — see category_detail_screen_test.dart for its own thorough
/// coverage; this file only confirms the route is actually reached), and
/// the four special categories (hygiene-granting, reviewer, contest, drrm —
/// all real screens as of Phase 13/14) route straight to their own service
/// screens instead — Migration.md Phase 9's documented routing split.
void main() {
  Future<void> goToInventory(WidgetTester tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    // Splash's element deactivates once we navigate away from it — grab a
    // fresh context from HomeScreen (currently live) before the second
    // navigation, rather than reusing the stale Splash one.
    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).push(AppRoutes.inventory);
    await tester.pumpAndSettle();
  }

  testWidgets('lists every category by name', (tester) async {
    await goToInventory(tester);

    for (final category in inventory_fixture.inventoryCategories) {
      await tester.ensureVisible(find.text(category.name));
      expect(find.text(category.name), findsOneWidget, reason: category.name);
    }
  });

  testWidgets('"Not Available" rolls up out-of-stock items across categories', (tester) async {
    await goToInventory(tester);

    await tester.tap(find.text('Not Available'));
    await tester.pumpAndSettle();

    // Globe 5G Connectivity Voucher (WiFi) and Umbrella (Borrowing) are both
    // OUT OF STOCK in the fixture — they live in different categories.
    expect(find.text('Globe 5G Connectivity Voucher'), findsOneWidget);
    await tester.ensureVisible(find.text('Umbrella'));
    expect(find.text('Umbrella'), findsOneWidget);
  });

  testWidgets('tapping the Back button pops back to Home', (tester) async {
    await goToInventory(tester);
    expect(find.byType(InventoryScreen), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Back to Home'));
    await tester.pumpAndSettle();

    expect(find.byType(InventoryScreen), findsNothing);
  });

  testWidgets('tapping a generic category opens Category Detail with its id', (tester) async {
    await goToInventory(tester);

    // "WiFi" (id: wifi) has no special routing — it should reach the real
    // CategoryDetailScreen (Phase 10) carrying its own id.
    final wifi = inventory_fixture.inventoryCategories.firstWhere((c) => c.id == 'wifi');
    await tester.tap(find.text(wifi.name));
    await tester.pumpAndSettle();

    expect(find.byType(CategoryDetailScreen), findsOneWidget);
    expect(find.text(wifi.name), findsOneWidget); // the header title, confirming it's THIS category
  });

  testWidgets('tapping Hygiene Essentials Granting routes to Hygiene, not Category Detail', (tester) async {
    await goToInventory(tester);

    final hygiene = inventory_fixture.inventoryCategories.firstWhere((c) => c.id == 'hygiene-granting');
    // Below the default 800x600 test viewport's fold — scroll it into view
    // first (same pattern profile_screen_test.dart's Phase 7 lesson found).
    await tester.ensureVisible(find.text(hygiene.name));
    await tester.tap(find.text(hygiene.name));
    await tester.pumpAndSettle();

    expect(find.byType(HygieneScreen), findsOneWidget);
  });

  testWidgets('tapping Reviewer Hub routes to Reviewer Hub, not Category Detail', (tester) async {
    await goToInventory(tester);

    final reviewer = inventory_fixture.inventoryCategories.firstWhere((c) => c.id == 'reviewer');
    await tester.ensureVisible(find.text(reviewer.name));
    await tester.tap(find.text(reviewer.name));
    await tester.pumpAndSettle();

    expect(find.byType(ReviewerHubScreen), findsOneWidget);
  });

  testWidgets('tapping Academic Contest Support routes to Academic Contest, not Category Detail', (tester) async {
    await goToInventory(tester);

    final contest = inventory_fixture.inventoryCategories.firstWhere((c) => c.id == 'contest');
    await tester.ensureVisible(find.text(contest.name));
    await tester.tap(find.text(contest.name));
    await tester.pumpAndSettle();

    expect(find.byType(AcademicContestScreen), findsOneWidget);
  });

  testWidgets('tapping DRRM-Related Assistance routes to DRRM, not Category Detail', (tester) async {
    await goToInventory(tester);

    final drrm = inventory_fixture.inventoryCategories.firstWhere((c) => c.id == 'drrm');
    await tester.ensureVisible(find.text(drrm.name));
    await tester.tap(find.text(drrm.name));
    await tester.pumpAndSettle();

    expect(find.byType(DrrmScreen), findsOneWidget);
  });
}
