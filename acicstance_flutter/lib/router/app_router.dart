import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/fixtures/services.dart' as services_fixture;
import '../screens/auth_screen.dart';
import '../screens/home_screen.dart';
import '../screens/inbox_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/placeholder_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/rewards_screen.dart';
import '../screens/splash_screen.dart';
import '../state/toast_store.dart';
import '../widgets/bottom_tab_bar.dart';
import 'open_service.dart';

/// Route paths, ported from acicstance-app's `app/navigation/types.ts`
/// (`RootStackParamList` / `TabParamList`). Mirrors INDEX.HTML's own
/// structure:
///  - Splash -> Auth -> Onboarding run once, in a plain stack (no back-swipe
///    to Auth once past onboarding, matching the source's one-way
///    `enterOnboarding()`/`enterHome()` transitions).
///  - Tabs (`showShellView()` in the source) holds the four bottom-nav
///    destinations, via a [StatefulShellRoute] — each tab keeps its own
///    navigation stack/scroll position when switching tabs, matching React
///    Navigation's bottom-tabs behavior.
///  - Every drill-down screen the source reaches via an `openX()/closeX()`
///    pair (Feedback, Printing, School Supplies, Inventory, ...) is a
///    top-level route OUTSIDE the shell, which is exactly how the source
///    hides `.bottom-nav` while one is open — a go_router route outside the
///    shell does the same for free.
///
/// Screens not yet migrated are wired to [PlaceholderScreen] until their
/// owning phase — see the phase comment on each route.
class AppRoutes {
  const AppRoutes._();

  static const splash = '/splash'; // Phase 1
  static const auth = '/auth'; // Phase 2
  static const onboarding = '/onboarding'; // Phase 3

  // Tab shell (Phase 4-7)
  static const home = '/home'; // Phase 4
  static const inbox = '/inbox'; // Phase 5 (Now Serving + Transaction History)
  static const rewards = '/rewards'; // Phase 6
  static const profile = '/profile'; // Phase 7

  // Drill-downs (pushed over the shell; each hides the bottom nav same as the source)
  static const servicesDirectory = '/services'; // Phase 8
  static const inventory = '/inventory'; // Phase 9
  static const categoryDetail = '/inventory/:categoryId'; // Phase 10
  static const itemDetail = '/inventory/:categoryId/:itemName'; // Phase 10
  static const printing = '/printing'; // Phase 11
  static const schoolSupplies = '/school-supplies'; // Phase 12
  static const hygiene = '/hygiene'; // Phase 13
  static const reviewerHub = '/reviewer-hub'; // Phase 13
  static const academicContest = '/academic-contest'; // Phase 14
  static const drrm = '/drrm'; // Phase 14
  static const faqs = '/faqs'; // Phase 15
  static const eventsList = '/events'; // Phase 15
  static const eventDetail = '/events/:eventId'; // Phase 15
  static const feedback = '/feedback'; // Phase 16
}

/// `fromHome` mirrors the source's fixed-`true` param the RN app documents
/// on `openService()` (see [openService] in this package) — Hygiene/
/// ReviewerHub/AcademicContest/Drrm all receive it unconditionally from
/// both call sites, so this query param carries that same fixed intent
/// rather than "which entry point".
///
/// `fromList` (Event Detail only) mirrors the `fromHome` pattern but
/// inverted: it's Event Detail's own back-button target — true when opened
/// from the All Events list (closes back to that list), false when opened
/// directly from Home's "Check This Out" row (closes back to Home).

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

GoRouter buildAppRouter() {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        // context.go (not push) mirrors the source's navigation.replace —
        // Splash is a one-way hand-off, never a back-stack destination.
        builder: (context, state) => SplashScreen(onDone: () => context.go(AppRoutes.auth)),
      ),
      GoRoute(
        path: AppRoutes.auth,
        // context.go mirrors the source's navigation.replace('Onboarding') —
        // Auth is a one-way hand-off, no back-swipe to Splash.
        builder: (context, state) => AuthScreen(onDone: () => context.go(AppRoutes.onboarding)),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        // context.go mirrors the source's navigation.replace('Tabs', {screen:
        // 'Home'}) — Onboarding is a one-way hand-off, no back-swipe to Auth.
        builder: (context, state) => OnboardingScreen(onDone: () => context.go(AppRoutes.home)),
      ),

      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => _TabShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) {
                  final toastStore = context.read<ToastStore>();
                  return HomeScreen(
                    onGoToRewards: () => _goToTab(context, AppRoutes.rewards),
                    onGoToInventory: () => context.push(AppRoutes.inventory),
                    onGoToFaqs: () => context.push(AppRoutes.faqs),
                    onGoToServicesDirectory: () => context.push(AppRoutes.servicesDirectory),
                    onOpenService: (index) {
                      // services fixture order is the routing contract — see
                      // data/fixtures/services.dart.
                      openService(context, services_fixture.services[index], toastStore);
                    },
                    onOpenEvent: (event) =>
                        context.push(Uri(path: '/events/${event.id}', queryParameters: const {'fromList': 'false'}).toString()),
                    onGoToEventsList: () => context.push(AppRoutes.eventsList),
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.inbox,
                builder: (context, state) => const InboxScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.rewards,
                builder: (context, state) => const RewardsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => ProfileScreen(
                  onGoToRewards: () => _goToTab(context, AppRoutes.rewards),
                  onGoToInbox: () => _goToTab(context, AppRoutes.inbox),
                  onGoToFeedback: () => context.push(AppRoutes.feedback),
                  // context.go (not push) mirrors the source's
                  // navigation.replace('Auth') — logging out is a one-way
                  // hand-off, no back-swipe into the authenticated shell.
                  onLoggedOut: () => context.go(AppRoutes.auth),
                ),
              ),
            ],
          ),
        ],
      ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.servicesDirectory,
        builder: (context, state) => const PlaceholderScreen(title: 'Services Directory', phase: 'Phase 8'),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.inventory,
        builder: (context, state) => const PlaceholderScreen(title: 'Inventory', phase: 'Phase 9'),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.categoryDetail,
        builder: (context, state) => PlaceholderScreen(
          title: 'Category Detail (${state.pathParameters['categoryId']})',
          phase: 'Phase 10',
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.itemDetail,
        builder: (context, state) => PlaceholderScreen(
          title: 'Item Detail (${state.pathParameters['itemName']})',
          phase: 'Phase 10',
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.printing,
        builder: (context, state) => const PlaceholderScreen(title: 'Free Printing', phase: 'Phase 11'),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.schoolSupplies,
        builder: (context, state) => const PlaceholderScreen(title: 'School Supplies', phase: 'Phase 12'),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.hygiene,
        builder: (context, state) => const PlaceholderScreen(title: 'Hygiene Essentials', phase: 'Phase 13'),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.reviewerHub,
        builder: (context, state) => const PlaceholderScreen(title: 'Reviewer Hub', phase: 'Phase 13'),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.academicContest,
        builder: (context, state) => const PlaceholderScreen(title: 'Academic Contest Support', phase: 'Phase 14'),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.drrm,
        builder: (context, state) => const PlaceholderScreen(title: 'DRRM-related Assistance', phase: 'Phase 14'),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.faqs,
        builder: (context, state) => const PlaceholderScreen(title: 'FAQs', phase: 'Phase 15'),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.eventsList,
        builder: (context, state) => const PlaceholderScreen(title: 'All Events', phase: 'Phase 15'),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.eventDetail,
        builder: (context, state) => PlaceholderScreen(
          title: 'Event Detail (${state.pathParameters['eventId']})',
          phase: 'Phase 15',
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.feedback,
        builder: (context, state) => const PlaceholderScreen(title: 'Feedback & Referral', phase: 'Phase 16'),
      ),
    ],
  );
}

void _goToTab(BuildContext context, String tabPath) {
  // Switches tabs via the StatefulShellRoute's own navigator (found through
  // go_router's built-in StatefulNavigationShell.of) rather than a plain
  // context.go, so each tab's own stack/scroll state is preserved — the
  // whole reason Phase 4 chose StatefulShellRoute over a plain ShellRoute.
  final index = switch (tabPath) {
    AppRoutes.home => 0,
    AppRoutes.inbox => 1,
    AppRoutes.rewards => 2,
    AppRoutes.profile => 3,
    _ => 0,
  };
  StatefulNavigationShell.of(context).goBranch(index);
}

/// Wraps the 4-tab [StatefulShellRoute]'s branch content with
/// [BottomTabBar], ports `showShellView()`/`.bottom-nav` shell wiring, via
/// acicstance-app's `app/navigation/TabNavigator.tsx`.
class _TabShell extends StatelessWidget {
  const _TabShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: BottomTabBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex),
      ),
    );
  }
}
