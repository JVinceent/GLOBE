// Phase 0/1/2/3/4/5/6/7/8/9/10/11/12/13/14/15/16 smoke test: the app boots
// to Auth after session restoration and every route in the go_router tree resolves to a real
// widget (see lib/router/app_router.dart) — no PlaceholderScreen routes
// remain as of Phase 16. Mirrors the RN project's own Phase 0 exit
// condition: "router smoke-navigates every route." Auth (Phase 2),
// Onboarding (Phase 3), Home (Phase 4), Inbox (Phase 5), Rewards (Phase 6),
// Profile (Phase 7), Services Directory (Phase 8), Inventory (Phase 9),
// Category/Item Detail (Phase 10), Free Printing (Phase 11), School
// Supplies (Phase 12), Hygiene/Reviewer Hub (Phase 13), Academic
// Contest/DRRM (Phase 14), FAQs/Events (Phase 15), and Feedback (Phase 16)
// are each checked separately below.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:acicstance_flutter/data/fixture/fixture_auth_repository.dart';
import 'package:acicstance_flutter/data/fixture_data/events.dart' as events_fixture;
import 'package:acicstance_flutter/main.dart';
import 'package:acicstance_flutter/models/user.dart';
import 'package:acicstance_flutter/router/app_router.dart';
import 'package:acicstance_flutter/screens/academic_contest_screen.dart';
import 'package:acicstance_flutter/screens/auth_screen.dart';
import 'package:acicstance_flutter/screens/category_detail_screen.dart';
import 'package:acicstance_flutter/screens/drrm_screen.dart';
import 'package:acicstance_flutter/screens/event_detail_screen.dart';
import 'package:acicstance_flutter/screens/events_list_screen.dart';
import 'package:acicstance_flutter/screens/faqs_screen.dart';
import 'package:acicstance_flutter/screens/feedback_screen.dart';
import 'package:acicstance_flutter/screens/home_screen.dart';
import 'package:acicstance_flutter/screens/hygiene_screen.dart';
import 'package:acicstance_flutter/screens/home/icons.dart' show NotificationBadge;
import 'package:acicstance_flutter/screens/inbox_screen.dart';
import 'package:acicstance_flutter/screens/inventory_screen.dart';
import 'package:acicstance_flutter/screens/item_detail_screen.dart';
import 'package:acicstance_flutter/screens/notifications_screen.dart';
import 'package:acicstance_flutter/screens/onboarding_screen.dart';
import 'package:acicstance_flutter/screens/printing_screen.dart';
import 'package:acicstance_flutter/screens/profile_screen.dart';
import 'package:acicstance_flutter/screens/reviewer_hub_screen.dart';
import 'package:acicstance_flutter/screens/rewards_screen.dart';
import 'package:acicstance_flutter/screens/school_supplies_screen.dart';
import 'package:acicstance_flutter/screens/services_directory_screen.dart';
import 'package:acicstance_flutter/screens/splash_screen.dart';
import 'package:acicstance_flutter/state/auth_store.dart';
import 'package:acicstance_flutter/widgets/app_button.dart';
import 'package:acicstance_flutter/widgets/app_dialog.dart';
import 'package:acicstance_flutter/widgets/bottom_tab_bar.dart';

import 'helpers/test_app.dart' show pumpDialog, tapDialogAction;

void main() {
  testWidgets('App opens Auth as soon as the session is restored', (WidgetTester tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();
    await tester.pump();

    expect(find.byType(AuthScreen), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SplashScreen), findsNothing);
  });

  for (final (user, route) in <(User?, Type)>[
    (null, AuthScreen),
    (const User(name: 'Incomplete'), AuthScreen),
    (const User(name: 'Student', section: '1A', program: 'BS Computer Science'), HomeScreen),
  ]) {
    testWidgets('A restored ${user?.name ?? 'signed-out'} session starts at $route', (tester) async {
      final authStore = AuthStore(FixtureAuthRepository(sessionUser: user));
      await authStore.restore();
      await tester.pumpWidget(AcicstanceApp(restoredAuthStore: authStore));

      expect(find.byType(route), findsOneWidget);
      expect(find.byType(SplashScreen), findsNothing);
      if (route == HomeScreen) await tester.pumpAndSettle();
    });
  }

  testWidgets('Onboarding route resolves to OnboardingScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    final context = tester.element(find.byType(SplashScreen));
    GoRouter.of(context).go(AppRoutes.onboarding);
    // Not pumpAndSettle — same Ambient reason as the Auth route above.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  testWidgets('Cancelling the Log In confirmation keeps Auth and signs nobody in', (tester) async {
    final auth = AuthStore(FixtureAuthRepository());
    await tester.pumpWidget(AcicstanceApp(restoredAuthStore: auth));

    await tester.enterText(find.byType(TextField).first, '21-00000');
    await tester.enterText(find.byType(TextField).last, 'password123');
    final logIn = find.widgetWithText(AppButton, 'Log In');
    await tester.ensureVisible(logIn);
    await tester.tap(logIn);
    await pumpDialog(tester);

    final cancel = find.widgetWithText(OutlinedButton, 'Cancel');
    final confirm = find.widgetWithText(FilledButton, 'Log in');
    expect(find.text('Log in?'), findsOneWidget);
    expect(tester.getSize(cancel).width, tester.getSize(confirm).width);
    expect(tester.widget<Dialog>(find.byType(Dialog)).backgroundColor, Colors.white);
    expect(find.descendant(of: find.byType(AppDialog), matching: find.byType(Icon)), findsNothing);

    await tester.tap(cancel);
    await pumpDialog(tester);
    expect(auth.currentUser, isNull);
    expect(find.byType(AuthScreen), findsOneWidget);
  });

  testWidgets('Guest confirmation keeps Auth on Cancel and opens onboarding on Continue', (tester) async {
    final auth = AuthStore(FixtureAuthRepository());
    await tester.pumpWidget(AcicstanceApp(restoredAuthStore: auth));
    final guest = find.text('Continue as Guest');
    await tester.ensureVisible(guest);
    await tester.tap(guest);
    await pumpDialog(tester);
    expect(find.text('Continue as guest?'), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Cancel'));
    await pumpDialog(tester);
    expect(auth.currentUser, isNull);
    expect(find.byType(OnboardingScreen), findsNothing);

    await tester.tap(guest);
    await tapDialogAction(tester, 'Continue');
    await tester.pump(const Duration(milliseconds: 450));
    expect(auth.currentUser?.guest, isTrue);
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  testWidgets('Home route resolves to HomeScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    final context = tester.element(find.byType(SplashScreen));
    GoRouter.of(context).go(AppRoutes.home);
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Inbox tab resolves to InboxScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    // Splash's element deactivates once we navigate away from it — grab a
    // fresh context from whichever screen is currently live before each
    // further GoRouter.of() call, rather than reusing a stale one.
    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).go(AppRoutes.inbox);
    await tester.pumpAndSettle();

    expect(find.byType(InboxScreen), findsOneWidget);
  });

  testWidgets('Rewards tab resolves to RewardsScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).go(AppRoutes.rewards);
    await tester.pumpAndSettle();

    expect(find.byType(RewardsScreen), findsOneWidget);
  });

  testWidgets('Profile tab opens without the shared brand and notifications strip', (WidgetTester tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).go(AppRoutes.profile);
    await tester.pumpAndSettle();

    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('aCICStance Corner'), findsNothing);
    expect(find.byTooltip('Notifications'), findsNothing);
  });

  testWidgets('Home, Activity, and Rewards share the unread badge and open notifications', (tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();
    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();

    expect(find.byType(NotificationBadge), findsOneWidget);
    final bell = find.byTooltip('Notifications');

    for (final (label, screen) in [
      ('Activity', InboxScreen),
      ('Rewards', RewardsScreen),
      ('Home', HomeScreen),
    ]) {
      await tester.tap(find.descendant(of: find.byType(BottomTabBar), matching: find.text(label)));
      await tester.pumpAndSettle();
      expect(find.text('aCICStance Corner'), findsOneWidget);
      expect(find.byType(NotificationBadge), label == 'Activity' ? findsOneWidget : findsNothing);

      await tester.tap(bell);
      await tester.pumpAndSettle();
      expect(find.byType(NotificationsScreen), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(screen), findsOneWidget);
      expect(find.byType(NotificationBadge), findsNothing);
    }
  });

  testWidgets('Services Directory route resolves to ServicesDirectoryScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).push(AppRoutes.servicesDirectory);
    await tester.pumpAndSettle();

    expect(find.byType(ServicesDirectoryScreen), findsOneWidget);
  });

  testWidgets('Inventory route resolves to InventoryScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).push(AppRoutes.inventory);
    await tester.pumpAndSettle();

    expect(find.byType(InventoryScreen), findsOneWidget);
  });

  testWidgets('Category Detail route resolves to CategoryDetailScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).push('/inventory/wifi');
    await tester.pumpAndSettle();

    expect(find.byType(CategoryDetailScreen), findsOneWidget);
  });

  testWidgets('Item Detail route resolves to ItemDetailScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).push('/inventory/wifi/${Uri.encodeComponent('Pocket WiFi Unit')}');
    await tester.pumpAndSettle();

    expect(find.byType(ItemDetailScreen), findsOneWidget);
  });

  testWidgets('Printing route resolves to PrintingScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).push(AppRoutes.printing);
    await tester.pumpAndSettle();

    expect(find.byType(PrintingScreen), findsOneWidget);
  });

  testWidgets('School Supplies route resolves to SchoolSuppliesScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).push(AppRoutes.schoolSupplies);
    await tester.pumpAndSettle();

    expect(find.byType(SchoolSuppliesScreen), findsOneWidget);
  });

  testWidgets('Hygiene route resolves to HygieneScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).push('${AppRoutes.hygiene}?fromHome=true');
    await tester.pumpAndSettle();

    expect(find.byType(HygieneScreen), findsOneWidget);
  });

  testWidgets('Reviewer Hub route resolves to ReviewerHubScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).push('${AppRoutes.reviewerHub}?fromHome=true');
    await tester.pumpAndSettle();

    expect(find.byType(ReviewerHubScreen), findsOneWidget);
  });

  testWidgets('Academic Contest route resolves to AcademicContestScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).push('${AppRoutes.academicContest}?fromHome=true');
    await tester.pumpAndSettle();

    expect(find.byType(AcademicContestScreen), findsOneWidget);
  });

  testWidgets('DRRM route resolves to DrrmScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).push('${AppRoutes.drrm}?fromHome=true');
    await tester.pumpAndSettle();

    expect(find.byType(DrrmScreen), findsOneWidget);
  });

  testWidgets('FAQs route resolves to FaqsScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).push(AppRoutes.faqs);
    await tester.pumpAndSettle();

    expect(find.byType(FaqsScreen), findsOneWidget);
  });

  testWidgets('Events List route resolves to EventsListScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).push(AppRoutes.eventsList);
    await tester.pumpAndSettle();

    expect(find.byType(EventsListScreen), findsOneWidget);
  });

  testWidgets('Event Detail route resolves to EventDetailScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    final eventId = events_fixture.events.first.id;
    GoRouter.of(tester.element(find.byType(HomeScreen)))
        .push(Uri(path: '/events/$eventId', queryParameters: const {'fromList': 'false'}).toString());
    await tester.pumpAndSettle();

    expect(find.byType(EventDetailScreen), findsOneWidget);
  });

  testWidgets('Feedback route resolves to FeedbackScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    final context = tester.element(find.byType(SplashScreen));
    GoRouter.of(context).go(AppRoutes.feedback);
    await tester.pumpAndSettle();

    expect(find.byType(FeedbackScreen), findsOneWidget);
  });
}
