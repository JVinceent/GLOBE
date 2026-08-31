// Phase 0/1/2/3/4/5/6/7 smoke test: the app boots to Splash and every other
// not-yet-migrated route in the go_router tree resolves to a
// PlaceholderScreen (see lib/router/app_router.dart). Mirrors the RN
// project's own Phase 0 exit condition: "router smoke-navigates every
// route." Auth (Phase 2), Onboarding (Phase 3), Home (Phase 4), Inbox
// (Phase 5), Rewards (Phase 6), and Profile (Phase 7) are checked
// separately below since they're real now.
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:acicstance_flutter/main.dart';
import 'package:acicstance_flutter/router/app_router.dart';
import 'package:acicstance_flutter/screens/auth_screen.dart';
import 'package:acicstance_flutter/screens/home_screen.dart';
import 'package:acicstance_flutter/screens/inbox_screen.dart';
import 'package:acicstance_flutter/screens/onboarding_screen.dart';
import 'package:acicstance_flutter/screens/placeholder_screen.dart';
import 'package:acicstance_flutter/screens/profile_screen.dart';
import 'package:acicstance_flutter/screens/rewards_screen.dart';
import 'package:acicstance_flutter/screens/splash_screen.dart';

void main() {
  testWidgets('App boots to Splash', (WidgetTester tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    // Splash runs a ~3.45s timeline before handing off — pump one frame
    // rather than pumpAndSettle, which would wait the whole thing out.
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);
  });

  testWidgets('Auth route resolves to AuthScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    final context = tester.element(find.byType(SplashScreen));
    GoRouter.of(context).go(AppRoutes.auth);
    // Not pumpAndSettle — Ambient's background blobs repeat forever, so the
    // widget tree never "settles". A couple of fixed-duration pumps is
    // enough for the route transition + tab-pill/animation to render.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(AuthScreen), findsOneWidget);
  });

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

  testWidgets('Profile tab resolves to ProfileScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    GoRouter.of(tester.element(find.byType(SplashScreen))).go(AppRoutes.home);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).go(AppRoutes.profile);
    await tester.pumpAndSettle();

    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  testWidgets('Every not-yet-migrated route resolves to a widget', (WidgetTester tester) async {
    final routesToCheck = <String>[
      AppRoutes.servicesDirectory,
      AppRoutes.inventory,
      AppRoutes.printing,
      AppRoutes.schoolSupplies,
      AppRoutes.hygiene,
      AppRoutes.reviewerHub,
      AppRoutes.academicContest,
      AppRoutes.drrm,
      AppRoutes.faqs,
      AppRoutes.eventsList,
      AppRoutes.feedback,
    ];

    // Drive navigation through the real app shell (AcicstanceApp), not a
    // bare MaterialApp.router — screens read the design system via
    // AppThemeScope, which only AcicstanceApp installs. Start from Auth
    // (routesToCheck[0]) rather than pumpAndSettle-ing through Splash's
    // multi-second timeline.
    await tester.pumpWidget(const AcicstanceApp());
    await tester.pump();

    final context = tester.element(find.byType(SplashScreen));
    final router = GoRouter.of(context);

    for (final route in routesToCheck) {
      router.go(route);
      await tester.pumpAndSettle();
      expect(find.byType(PlaceholderScreen), findsOneWidget, reason: 'route $route did not resolve');
    }
  });
}
