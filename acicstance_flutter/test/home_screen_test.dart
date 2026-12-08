import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/data/fixture/fixture_auth_repository.dart';
import 'package:acicstance_flutter/models/models.dart';
import 'package:acicstance_flutter/screens/home_screen.dart';
import 'package:acicstance_flutter/state/auth_store.dart';
import 'helpers/test_app.dart';

/// Behavioral tests for Home: every card is an entry point with the correct
/// callback wired, and the hero greeting card reflects the signed-in user
/// (or guest fallback) and time of day.
void main() {
  Future<void> pumpHome(
    WidgetTester tester, {
    VoidCallback? onGoToRewards,
    VoidCallback? onGoToInventory,
    VoidCallback? onGoToHistory,
    VoidCallback? onGoToFaqs,
    VoidCallback? onGoToServicesDirectory,
    ValueChanged<Service>? onOpenService,
    VoidCallback? onGoToEventsList,
    VoidCallback? onTapSearch,
    AuthStore? authStore,
    DateTime Function()? now,
  }) async {
    await tester.pumpWidget(
      testApp(
        HomeScreen(
          onGoToRewards: onGoToRewards ?? () {},
          onGoToInventory: onGoToInventory ?? () {},
          onGoToHistory: onGoToHistory,
          onGoToFaqs: onGoToFaqs ?? () {},
          onGoToServicesDirectory: onGoToServicesDirectory ?? () {},
          onOpenService: onOpenService ?? (_) {},
          onOpenEvent: (_) {},
          onGoToEventsList: onGoToEventsList ?? () {},
          onTapSearch: onTapSearch,
          now: now ?? () => DateTime(2026, 8, 20, 9),
        ),
        authStore: authStore,
        withToast: false,
      ),
    );
    // pumpAndSettle — see the golden test's doc comment for why a single
    // fixed-duration pump doesn't settle Reveal's timer-triggered tweens.
    await tester.pumpAndSettle();
  }

  testWidgets('greets a signed-in student by first name with their program badge', (tester) async {
    final auth = AuthStore(
      FixtureAuthRepository(
        sessionUser: const User(name: 'Athena Cruz', program: 'BSCS', section: '3101'),
      ),
    );
    await auth.restore();
    await pumpHome(tester, authStore: auth, now: () => DateTime(2026, 8, 20, 14));

    expect(find.text('GOOD AFTERNOON'), findsOneWidget);
    expect(find.text('Hi, Athena!'), findsOneWidget);
    expect(find.text('BSCS'), findsOneWidget);
  });

  testWidgets('greets guest users with Welcome, Red Spartan! and Guest badge', (tester) async {
    final auth = AuthStore(FixtureAuthRepository())..continueAsGuest();
    await pumpHome(tester, authStore: auth, now: () => DateTime(2026, 8, 20, 9));

    expect(find.text('GOOD MORNING'), findsOneWidget);
    expect(find.text('Welcome, Red Spartan!'), findsOneWidget);
    expect(find.text('Guest'), findsOneWidget);
  });

  testWidgets('tapping Inventory in Quick Access calls onGoToInventory', (tester) async {
    var called = false;
    await pumpHome(tester, onGoToInventory: () => called = true);

    await tester.tap(find.text('Inventory'));
    expect(called, true);
  });

  testWidgets('tapping FAQs in Quick Access calls onGoToFaqs', (tester) async {
    var called = false;
    await pumpHome(tester, onGoToFaqs: () => called = true);

    await tester.tap(find.text('FAQs'));
    expect(called, true);
  });

  testWidgets('tapping History in Quick Access calls onGoToHistory', (tester) async {
    var called = false;
    await pumpHome(tester, onGoToHistory: () => called = true);

    await tester.tap(find.text('History'));
    expect(called, true);
  });

  testWidgets('tapping Search in the header calls onTapSearch', (tester) async {
    var called = false;
    await pumpHome(tester, onTapSearch: () => called = true);

    await tester.tap(find.bySemanticsLabel('Search'));
    expect(called, true);
  });

  testWidgets('tapping "View More Services" calls onGoToServicesDirectory', (tester) async {
    var called = false;
    await pumpHome(tester, onGoToServicesDirectory: () => called = true);

    await tester.tap(find.text('View More Services'));
    expect(called, true);
  });

  testWidgets('tapping "View More" on Check This Out calls onGoToEventsList', (tester) async {
    var called = false;
    await pumpHome(tester, onGoToEventsList: () => called = true);

    // Check This Out sits below the fold on the default test surface —
    // scroll it into view before tapping.
    await tester.ensureVisible(find.text('View More'));
    await tester.pump();
    await tester.tap(find.text('View More'));
    expect(called, true);
  });

  testWidgets('tapping the first service card calls onOpenService with that service', (tester) async {
    Service? opened;
    await pumpHome(tester, onOpenService: (s) => opened = s);

    await tester.ensureVisible(find.text('Free Printing'));
    await tester.pump();
    await tester.tap(find.text('Free Printing'));
    expect(opened?.id, 'printing');
  });
}
