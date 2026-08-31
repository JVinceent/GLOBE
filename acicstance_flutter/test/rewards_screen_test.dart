import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/data/fixtures/rewards.dart' as rewards_fixture;
import 'package:acicstance_flutter/screens/rewards_screen.dart';
import 'package:acicstance_flutter/state/toast_store.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';
import 'package:acicstance_flutter/widgets/app_toast.dart';

/// Behavioral parity for Rewards against acicstance-app's
/// `app/screens/Rewards.tsx` and `rewards/RedeemCard.tsx`: the balance,
/// stats, redeem tiles, earn rules, and ledger all render straight off the
/// fixtures, and every redeem-related tap shows the documented stub toast
/// rather than doing anything real (Migration.md Phase 6: redemption stays
/// a prototype stub, not a live transaction).
void main() {
  Future<void> pumpRewards(WidgetTester tester, {bool withToast = false}) async {
    final theme = AppTheme.forMode(ThemeMode2.light);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ToastStore(),
        // AppThemeScope wraps the WHOLE MaterialApp (matching main.dart),
        // not just `home:` — otherwise AppToast, injected by `builder`
        // above `home:` in the tree, has no AppThemeScope ancestor (see
        // inbox_screen_test.dart, which found this the hard way in Phase 5).
        child: AppThemeScope(
          theme: theme,
          child: MaterialApp(
            theme: theme.toThemeData(),
            builder: withToast ? (context, child) => Stack(children: [?child, const AppToast()]) : null,
            home: const RewardsScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Balance, stats, and ledger render straight from the fixtures', (tester) async {
    await pumpRewards(tester);

    // Not '1,240' alone — pointsHistory's first entry's `sub` also contains
    // "Bal 1,240", so a bare substring match finds both the balance hero AND
    // that ledger row. " pts" (with the RichText's own leading space before
    // the "pts" span) is unique to the balance card.
    expect(find.textContaining('1,240 pts', findRichText: true), findsOneWidget);
    expect(find.text('3,850'), findsOneWidget); // lifetime
    expect(find.text('2,610'), findsOneWidget); // redeemed
    expect(find.text('24'), findsOneWidget); // completed
    expect(find.text(rewards_fixture.redeemOptions.first.name), findsOneWidget);
    expect(find.text(rewards_fixture.earnRules.first.name), findsOneWidget);
    expect(find.text(rewards_fixture.pointsHistory.first.name), findsOneWidget);
  });

  testWidgets('Tapping "Redeem points" scrolls the Redeem Points card into view', (tester) async {
    await pumpRewards(tester);

    // find.text searches the whole widget tree, not just what's currently
    // visible in the viewport, so an off-screen widget inside a
    // SingleChildScrollView is still "found" pre-scroll — checking presence
    // can't prove a scroll happened. Read the ScrollController's offset
    // instead: 0 before the tap, greater than 0 after Scrollable.ensureVisible
    // has actually scrolled the Redeem Points card into view.
    final scrollableState = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(scrollableState.position.pixels, 0);

    await tester.tap(find.text('Redeem points'));
    await tester.pumpAndSettle();

    expect(scrollableState.position.pixels, greaterThan(0));
    expect(find.text('Redeem Points'), findsOneWidget);
  });

  testWidgets('Tapping a reward tile shows the documented per-reward stub toast', (tester) async {
    await pumpRewards(tester, withToast: true);

    final reward = rewards_fixture.redeemOptions.first;
    await tester.tap(find.text(reward.name));
    await tester.pump();
    // Advance partway into AppToast's ~320ms enter tween — see
    // inbox_screen_test.dart's doc comment for why not pumpAndSettle.
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Redeem ${reward.name} — this screen isn’t built yet.'), findsOneWidget);
  });

  testWidgets('Tapping "View More" shows the documented redeem-card stub toast', (tester) async {
    await pumpRewards(tester, withToast: true);

    await tester.tap(find.text('View More →'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Redeem Points — this screen isn’t built yet.'), findsOneWidget);
  });
}
