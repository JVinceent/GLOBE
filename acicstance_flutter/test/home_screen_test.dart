import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/data/fixtures/rewards.dart' as rewards_fixture;
import 'package:acicstance_flutter/screens/home_screen.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';

/// Behavioral parity for Home against acicstance-app's
/// `app/screens/Home.tsx`: every card is an entry point with the correct
/// callback wired, and the affordable-rewards count matches the source's
/// `redeemOptions.filter((opt) => userPoints >= opt.costPts).length`.
void main() {
  Future<void> pumpHome(
    WidgetTester tester, {
    VoidCallback? onGoToRewards,
    VoidCallback? onGoToInventory,
    VoidCallback? onGoToFaqs,
    VoidCallback? onGoToServicesDirectory,
    ValueChanged<int>? onOpenService,
    VoidCallback? onGoToEventsList,
  }) async {
    final theme = AppTheme.forMode(ThemeMode2.light);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme.toThemeData(),
        home: AppThemeScope(
          theme: theme,
          child: HomeScreen(
            onGoToRewards: onGoToRewards ?? () {},
            onGoToInventory: onGoToInventory ?? () {},
            onGoToFaqs: onGoToFaqs ?? () {},
            onGoToServicesDirectory: onGoToServicesDirectory ?? () {},
            onOpenService: onOpenService ?? (_) {},
            onOpenEvent: (_) {},
            onGoToEventsList: onGoToEventsList ?? () {},
          ),
        ),
      ),
    );
    // pumpAndSettle — see the golden test's doc comment for why a single
    // fixed-duration pump doesn't settle Reveal's timer-triggered tweens.
    await tester.pumpAndSettle();
  }

  testWidgets('tapping the points card calls onGoToRewards', (tester) async {
    var called = false;
    await pumpHome(tester, onGoToRewards: () => called = true);

    await tester.tap(find.text('aCICSt Points'));
    expect(called, true);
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

  testWidgets('tapping the first service card calls onOpenService with index 0', (tester) async {
    int? openedIndex;
    await pumpHome(tester, onOpenService: (i) => openedIndex = i);

    await tester.tap(find.text('Free Printing'));
    expect(openedIndex, 0);
  });

  testWidgets('affordable rewards count matches redeemOptions <= userPoints', (tester) async {
    final expected = rewards_fixture.redeemOptions
        .where((opt) => rewards_fixture.userPoints >= opt.costPts)
        .length;
    await pumpHome(tester);

    expect(find.textContaining('$expected reward'), findsOneWidget);
  });
}
