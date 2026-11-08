import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/fixtures/events.dart' as events_fixture;
import '../data/fixtures/inventory.dart' as inventory_fixture;
import '../data/fixtures/services.dart' as services_fixture;
import '../models/models.dart';
import '../screens/academic_contest_screen.dart';
import '../screens/auth_screen.dart';
import '../screens/category_detail_screen.dart';
import '../screens/drrm_screen.dart';
import '../screens/event_detail_screen.dart';
import '../screens/events_list_screen.dart';
import '../screens/faqs_screen.dart';
import '../screens/feedback_screen.dart';
import '../screens/home_screen.dart';
import '../screens/hygiene_screen.dart';
import '../screens/inbox_screen.dart';
import '../screens/inventory_screen.dart';
import '../screens/item_detail_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/my_requests/in_progress_screen.dart';
import '../screens/my_requests/request_status_screen.dart';
import '../screens/my_requests/to_receive_screen.dart';
import '../screens/my_requests/to_rate_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/printing_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/reviewer_hub_screen.dart';
import '../screens/school_supplies_screen.dart';
import '../screens/rewards_screen.dart';
import '../screens/services_directory_screen.dart';
import '../screens/splash_screen.dart';
import '../state/toast_store.dart';
import '../widgets/bottom_tab_bar.dart';
import 'open_service.dart';
import '../screens/activity_history_screen.dart';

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
/// All routes are now implemented as of Phase 16 — no [PlaceholderScreen]
/// routes remain.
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
  static const notifications = '/notifications';

  // My Requests drill-downs (pushed from the Activity screen's My Requests grid)
  static const requestStatus = '/inbox/request-status';
  static const activityHistory = '/inbox/history';
  static const inProgress = '/inbox/in-progress';
  static const toReceive = '/inbox/to-receive';
  static const toRate = '/inbox/to-rate';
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

/// [isSignedIn] resolves once session restore finishes; the splash awaits it
/// to skip Auth for a student who is still signed in from last time.
GoRouter buildAppRouter({Future<bool> Function()? isSignedIn}) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        // context.go (not push) mirrors the source's navigation.replace —
        // Splash is a one-way hand-off, never a back-stack destination.
        builder: (context, state) => SplashScreen(
          onDone: () async {
            final signedIn = await (isSignedIn?.call() ?? Future.value(false));
            if (!context.mounted) return;
            context.go(signedIn ? AppRoutes.home : AppRoutes.auth);
          },
        ),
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
                    onTapNotifications: () => context.push(AppRoutes.notifications),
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
        builder: (context, state) => ServicesDirectoryScreen(onBack: () => Navigator.of(context).pop()),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.inventory,
                builder: (context, state) => InventoryScreen(
          onBack: () => Navigator.of(context).pop(),
          onOpenCategory: (category) => _openInventoryCategory(context, category),
          onOpenItem: (category, item) =>
              context.push('/inventory/${category.id}/${Uri.encodeComponent(item.name)}'),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.categoryDetail,
        builder: (context, state) {
          final categoryId = state.pathParameters['categoryId'];
          final category = _firstWhereOrNull(inventory_fixture.inventoryCategories, (c) => c.id == categoryId);
          // Mirrors the source's `if (!category) return null;` — an
          // unknown/stale categoryId renders nothing rather than a crash or
          // an invented fallback.
          if (category == null) return const SizedBox.shrink();

          return CategoryDetailScreen(
            category: category,
            onBack: () => Navigator.of(context).pop(),
            onOpenItem: (item) => context.push('/inventory/$categoryId/${Uri.encodeComponent(item.name)}'),
            onOpenSummary: () {
              final summary = category.summary;
              if (summary == null) return;
              context.push('/inventory/$categoryId/${Uri.encodeComponent(summary.title)}');
            },
            onOpenFeedback: () => context.push(AppRoutes.feedback),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.itemDetail,
        builder: (context, state) {
          final categoryId = state.pathParameters['categoryId'];
          final itemName = state.pathParameters['itemName'];
          final category = _firstWhereOrNull(inventory_fixture.inventoryCategories, (c) => c.id == categoryId);

          // Looked up by {categoryId, itemName} rather than passed the whole
          // object (route params must be serializable) — matches against
          // items/materials/slots, or synthesizes an item from `summary`
          // when itemName matches summary.title (mirrors the source's
          // Object.assign({name:summary.title,...}, summary)).
          final item = _firstWhereOrNull(category?.items, (i) => i.name == itemName) ??
              _firstWhereOrNull(category?.materials, (i) => i.name == itemName) ??
              _firstWhereOrNull(category?.slots, (i) => i.name == itemName) ??
              (category?.summary != null && category!.summary!.title == itemName
                  ? InventoryItem(
                      name: category.summary!.title,
                      sub: category.summary!.sub,
                      status: category.summary!.status,
                      action: category.summary!.action,
                      info: category.summary!.info,
                    )
                  : null);

          // Mirrors the source's `if (!category || !item) return null;`.
          if (category == null || item == null) return const SizedBox.shrink();

          final isService = category.kind == InventoryKind.slots || category.kind == InventoryKind.application;

          return ItemDetailScreen(
            item: item,
            isService: isService,
            onBack: () => Navigator.of(context).pop(),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.printing,
        builder: (context, state) => PrintingScreen(onBack: () => Navigator.of(context).pop()),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.schoolSupplies,
        builder: (context, state) => SchoolSuppliesScreen(onBack: () => Navigator.of(context).pop()),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.hygiene,
        builder: (context, state) => HygieneScreen(
          fromHome: state.uri.queryParameters['fromHome'] == 'true',
          onBack: () => Navigator.of(context).pop(),
          onBackToHome: () => context.go(AppRoutes.home),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.reviewerHub,
        builder: (context, state) => ReviewerHubScreen(
          fromHome: state.uri.queryParameters['fromHome'] == 'true',
          onBack: () => Navigator.of(context).pop(),
          onBackToHome: () => context.go(AppRoutes.home),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.academicContest,
        builder: (context, state) => AcademicContestScreen(
          fromHome: state.uri.queryParameters['fromHome'] == 'true',
          onBack: () => Navigator.of(context).pop(),
          onBackToHome: () => context.go(AppRoutes.home),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.drrm,
        builder: (context, state) => DrrmScreen(
          fromHome: state.uri.queryParameters['fromHome'] == 'true',
          onBack: () => Navigator.of(context).pop(),
          onBackToHome: () => context.go(AppRoutes.home),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.faqs,
        builder: (context, state) => FaqsScreen(onBack: () => context.go(AppRoutes.home)),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.eventsList,
        builder: (context, state) => EventsListScreen(
          onBack: () => context.go(AppRoutes.home),
          onOpenEvent: (event) => context.push(
            Uri(path: '/events/${event.id}', queryParameters: const {'fromList': 'true'}).toString(),
          ),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.eventDetail,
        builder: (context, state) {
          final eventId = state.pathParameters['eventId'];
          EventItem? event;
          for (final e in events_fixture.events) {
            if (e.id == eventId) {
              event = e;
              break;
            }
          }
          // Mirrors the source's `if (!event) return null;`.
          if (event == null) return const SizedBox.shrink();

          return EventDetailScreen(
            event: event,
            fromList: state.uri.queryParameters['fromList'] == 'true',
            onBackToList: () => Navigator.of(context).pop(),
            onBackToHome: () => context.go(AppRoutes.home),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.feedback,
        builder: (context, state) => FeedbackScreen(onBack: () => Navigator.of(context).pop()),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.notifications,
        builder: (context, state) => NotificationsScreen(onBack: () => Navigator.of(context).pop()),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.requestStatus,
        builder: (context, state) => RequestStatusScreen(onBack: () => Navigator.of(context).pop()),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.inProgress,
        builder: (context, state) => InProgressScreen(onBack: () => Navigator.of(context).pop()),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.toReceive,
        builder: (context, state) => ToReceiveScreen(onBack: () => Navigator.of(context).pop()),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.toRate,
        builder: (context, state) => ToRateScreen(onBack: () => Navigator.of(context).pop()),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.activityHistory,
        builder: (context, state) => ActivityHistoryScreen(onBack: () => Navigator.of(context).pop()),
      ),
    ],
  );
}

/// A minimal `firstWhereOrNull` — Dart's core `Iterable` has no null-safe
/// find, and adding `package:collection` as a direct dependency for one
/// helper isn't worth it here (it's already a transitive dependency via
/// flutter_test, not declared directly in pubspec.yaml).
T? _firstWhereOrNull<T>(Iterable<T>? items, bool Function(T) test) {
  if (items == null) return null;
  for (final item in items) {
    if (test(item)) return item;
  }
  return null;
}

/// Mirrors the source's `openCategory()` switch (~line 3298 of INDEX.HTML,
/// via acicstance-app's `app/screens/Inventory.tsx`): four categories route
/// straight to their own existing service screens with `fromHome: false`
/// (their OWN back button returns to Inventory, not Home — see
/// `open_service.dart`'s doc comment on the same param from the opposite
/// direction), everything else opens CategoryDetail (Phase 10) with the
/// category's id.
void _openInventoryCategory(BuildContext context, InventoryCategory category) {
  switch (category.id) {
    case 'hygiene-granting':
      context.push('${AppRoutes.hygiene}?fromHome=false');
      return;
    case 'reviewer':
      context.push('${AppRoutes.reviewerHub}?fromHome=false');
      return;
    case 'contest':
      context.push('${AppRoutes.academicContest}?fromHome=false');
      return;
    case 'drrm':
      context.push('${AppRoutes.drrm}?fromHome=false');
      return;
    default:
      context.push('/inventory/${category.id}');
  }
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
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: BottomTabBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex),
      ),
    );
  }
}