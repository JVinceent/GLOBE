import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:acicstance_flutter/data/fixture_data/inventory.dart' as inventory_fixture;
import 'package:acicstance_flutter/main.dart';
import 'package:acicstance_flutter/models/models.dart';
import 'package:acicstance_flutter/router/app_router.dart';
import 'package:acicstance_flutter/screens/home_screen.dart';
import 'package:acicstance_flutter/screens/feedback_screen.dart';
import 'package:acicstance_flutter/screens/item_detail_screen.dart';
import 'package:acicstance_flutter/screens/splash_screen.dart';
import 'package:acicstance_flutter/widgets/app_toast.dart';

/// Behavioral parity for Category Detail against acicstance-app's
/// `app/screens/CategoryDetail.tsx`: an `items`-kind category lists every
/// item and opens Item Detail on tap, an `application`-kind category shows
/// only its Summary Card and opens Item Detail with the summary's own
/// title as the synthesized item name (mirrors the source's
/// `Object.assign({name:summary.title,...}, summary)`), and a `links`-kind
/// category routes its one "submit" action to Feedback while every other
/// link shows the documented stub toast.
void main() {
  Future<void> goToCategory(WidgetTester tester, String categoryId) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).push('/inventory/$categoryId');
    await tester.pumpAndSettle();
  }

  testWidgets('items-kind category (wifi) lists every item by name', (tester) async {
    await goToCategory(tester, 'wifi');

    final wifi = inventory_fixture.inventoryCategories.firstWhere((c) => c.id == 'wifi');
    for (final item in wifi.items!) {
      expect(find.text(item.name), findsOneWidget);
    }
  });

  testWidgets('tapping an item opens Item Detail for that item', (tester) async {
    await goToCategory(tester, 'wifi');

    await tester.tap(find.text('Pocket WiFi Unit'));
    await tester.pumpAndSettle();

    expect(find.byType(ItemDetailScreen), findsOneWidget);
    expect(find.text('Pocket WiFi Unit'), findsOneWidget);
  });

  testWidgets('application-kind category (contest) shows only the Summary Card, no item list', (tester) async {
    await goToCategory(tester, 'contest');

    final contest = inventory_fixture.inventoryCategories.firstWhere((c) => c.id == 'contest');
    // findsWidgets, not findsOneWidget — the category's own header title and
    // the Summary Card's title are the same string here ("Academic Contest
    // Support" is both `category.name` and `summary.title`), so it
    // legitimately renders twice.
    expect(find.text(contest.summary!.title), findsWidgets);
    expect(find.text(contest.summary!.action.label), findsOneWidget);
  });

  testWidgets('tapping the Summary Card opens Item Detail synthesized from summary.title', (tester) async {
    await goToCategory(tester, 'contest');

    await tester.tap(find.text('Academic Contest Support').last);
    await tester.pumpAndSettle();

    expect(find.byType(ItemDetailScreen), findsOneWidget);
    // The button label on Item Detail is the action's own label
    // ("Request Support"), which only renders if the synthesized item's
    // action/status/info survived the Object.assign-equivalent lookup.
    expect(find.text('Request Support'), findsOneWidget);
  });

  testWidgets('links-kind category (feedback-referral): "Submit a Concern" routes to Feedback', (tester) async {
    await goToCategory(tester, 'feedback-referral');

    await tester.tap(find.text('Submit a Concern'));
    await tester.pumpAndSettle();

    expect(find.byType(FeedbackScreen), findsOneWidget);
  });

  testWidgets('links-kind category: "Request a Referral" shows the documented stub toast', (tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).push('/inventory/feedback-referral');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Request a Referral'));
    await tester.pump();
    // Advance partway into AppToast's ~320ms enter tween — see
    // inbox_screen_test.dart's doc comment for why not pumpAndSettle.
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Request a Referral — this screen isn’t built yet.'), findsOneWidget);
    expect(find.byType(AppToast), findsOneWidget);
  });

  testWidgets('donated category (donation) shows the community-donated tag', (tester) async {
    await goToCategory(tester, 'donation');

    expect(find.text('Community-donated resources'), findsOneWidget);
  });

  testWidgets('non-donated category (wifi) does not show the community-donated tag', (tester) async {
    await goToCategory(tester, 'wifi');

    expect(find.text('Community-donated resources'), findsNothing);
  });
}
