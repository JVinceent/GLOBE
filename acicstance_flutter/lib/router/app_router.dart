import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../content/referral_links.dart';
import '../data/repositories/catalog_repository.dart';
import '../models/models.dart';
import '../screens/academic_contest_screen.dart';
import '../screens/tutoring_screen.dart';
import '../screens/tutoring/role_screen.dart';
import '../screens/tutoring/tutee_screen.dart';
import '../screens/tutoring/tutor_screen.dart';
import '../screens/auth_screen.dart';
import '../screens/category_detail_screen.dart';
import '../screens/drrm_screen.dart';
import '../screens/event_detail_screen.dart';
import '../screens/events_list_screen.dart';
import '../screens/faqs_screen.dart';
import '../screens/globe_student_program_screen.dart';
import '../screens/feedback_screen.dart';
import '../screens/rate_service_screen.dart';
import '../screens/home_screen.dart';
import '../screens/home_search_screen.dart';
import '../screens/hygiene_screen.dart';
import '../screens/inbox_screen.dart';
import '../screens/inventory_screen.dart';
import '../screens/linked_accounts_screen.dart';
import '../screens/item_detail_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/my_requests/in_progress_screen.dart';
import '../screens/my_requests/request_status_screen.dart';
import '../screens/my_requests/to_receive_screen.dart';
import '../screens/my_requests/to_rate_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/personal_details_screen.dart';
import '../screens/printing_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/referrals_screen.dart';
import '../screens/reviewer_hub_screen.dart';
import '../screens/school_supplies_screen.dart';
import '../screens/rewards_screen.dart';
import '../screens/services_directory_screen.dart';
import '../screens/splash_screen.dart';
import '../state/auth_store.dart';
import '../screens/officer_console/events_screen.dart';
import '../screens/officer_console/faqs_screen.dart';
import '../screens/officer_console/members_screen.dart';
import '../screens/officer_console/slots_screen.dart';
import '../screens/officer_console/stock_screen.dart';
import '../screens/officer_console_screen.dart';
import '../screens/officer_item_requests_screen.dart';
import '../screens/officer_print_queue_screen.dart';
import '../screens/request_detail_screen.dart';
import '../widgets/bottom_tab_bar.dart';
import 'open_service.dart';
import '../screens/activity_history_screen.dart';
import '../widgets/load_builder.dart';
import '../widgets/screen.dart';
import '../widgets/back_button.dart';
import '../theme/app_theme.dart';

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
  static const tutoring = '/tutoring';
  static const tutoringRole = '/tutoring/role';
  static const tutoringTutee = '/tutoring/tutee';
  static const tutoringTutor = '/tutoring/tutor';
  static const academicContest = '/academic-contest'; // Phase 14
  static const drrm = '/drrm'; // Phase 14
  static const faqs = '/faqs'; // Phase 15
  // Nested under Home so the bottom tab bar stays visible.
  static const globeStudentProgram = '/home/globe-student-program';
  static const eventsList = '/events'; // Phase 15
  static const eventDetail = '/events/:eventId'; // Phase 15
  static const feedback = '/feedback'; // Phase 16
  static const rateService = '/rate-service'; // takes a ToRateItem as `extra`
  static const notifications = '/notifications';
  static const search = '/search';
  static const referrals = '/referrals';
  static const personalDetails = '/profile/details';
  static const linkedAccounts = '/profile/linked-accounts';

  // My Requests drill-downs (pushed from the Activity screen's My Requests grid)
  static const requestStatus = '/inbox/request-status';
  static const activityHistory = '/inbox/history';
  static const inProgress = '/inbox/in-progress';
  static const toReceive = '/inbox/to-receive';
  static const toRate = '/inbox/to-rate';

  // B3
  static const requestDetail = '/request/:requestId'; // View Request
  static String requestDetailFor(String id) => '/request/${Uri.encodeComponent(id)}';
  static const officerPrintQueue = '/officer/print-queue'; // officers only
  static const officerItemRequests = '/officer/item-requests'; // officers only (B4)
  static const officerConsole = '/officer'; // officers only (B5)
  static const officerStock = '/officer/stock';
  static const officerSlots = '/officer/slots';
  static const officerMembers = '/officer/members'; // admins only
  static const officerEvents = '/officer/events';
  static const officerFaqs = '/officer/faqs';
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
GoRouter buildAppRouter({String initialLocation = AppRoutes.splash, Future<bool> Function()? isSignedIn}) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        // context.go (not push) mirrors the source's navigation.replace —
        // Splash is a one-way hand-off, never a back-stack destination.
        pageBuilder: (context, state) => NoTransitionPage(
          key: state.pageKey,
          child: SplashScreen(
            onDone: () async {
              final signedIn = await (isSignedIn?.call() ?? Future.value(false));
              if (!context.mounted) return;
              context.go(signedIn ? AppRoutes.home : AppRoutes.auth);
            },
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.auth,
        // context.go mirrors the source's navigation.replace('Onboarding') —
        // Auth is a one-way hand-off, no back-swipe to Splash.
        builder: (context, state) => AuthScreen(
          referralCode: state.uri.queryParameters['referral'],
          onDone: () => context.go(AppRoutes.onboarding),
        ),
      ),
      GoRoute(
        path: referralInviteRoute,
        redirect: (context, state) => Uri(
          path: AppRoutes.auth,
          queryParameters: {'referral': state.pathParameters['code']!},
        ).toString(),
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
                  return HomeScreen(
                    onGoToRewards: () => _goToTab(context, AppRoutes.rewards),
                    onGoToInventory: () => context.push(AppRoutes.inventory),
                    onGoToHistory: () => context.push(AppRoutes.activityHistory),
                    onGoToFaqs: () => context.push(AppRoutes.faqs),
                    onGoToServicesDirectory: () => context.push(AppRoutes.servicesDirectory),
                    onOpenService: (service) => openService(context, service),
                    onOpenEvent: (event) =>
                        context.push(Uri(path: '/events/${event.id}', queryParameters: const {'fromList': 'false'}).toString()),
                    onGoToEventsList: () => context.push(AppRoutes.eventsList),
                    onTapNotifications: () => context.push(AppRoutes.notifications),
                  );
                },
                routes: [
                  GoRoute(
                    path: 'globe-student-program',
                    builder: (context, state) => GlobeStudentProgramScreen(onTapNotifications: () => context.push(AppRoutes.notifications)),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.inbox,
                builder: (context, state) => InboxScreen(
                  onTapNotifications: () => context.push(AppRoutes.notifications),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.rewards,
                builder: (context, state) => RewardsScreen(
                  onTapNotifications: () => context.push(AppRoutes.notifications),
                ),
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
                  onGoToReferrals: () => context.push(AppRoutes.referrals),
                  onGoToPersonalDetails: () => context.push(AppRoutes.personalDetails),
                  onGoToLinkedAccounts: () => context.push(AppRoutes.linkedAccounts),
                  onOpenOfficerConsole: () => context.push(AppRoutes.officerConsole),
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
          final categoryId = state.pathParameters['categoryId']!;
          // Loaded by id, live (stock updates while open). An unknown/stale
          // id renders nothing, mirroring the source's `if (!category)`.
          return _Resolve<InventoryCategory>(
            load: (repo) => repo.inventoryCategory(categoryId),
            live: true,
            builder: (context, category) => CategoryDetailScreen(
            category: category,
            onBack: () => Navigator.of(context).pop(),
            onOpenItem: (item) => context.push('/inventory/$categoryId/${Uri.encodeComponent(item.name)}'),
            onOpenSummary: () {
              final summary = category.summary;
              if (summary == null) return;
              context.push('/inventory/$categoryId/${Uri.encodeComponent(summary.title)}');
            },
            onOpenFeedback: () => context.push(AppRoutes.feedback),
          ),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.itemDetail,
        builder: (context, state) {
          final categoryId = state.pathParameters['categoryId']!;
          final itemName = state.pathParameters['itemName'];
          return _Resolve<InventoryCategory>(
            load: (repo) => repo.inventoryCategory(categoryId),
            live: true,
            builder: (context, category) {

          // Looked up by {categoryId, itemName} rather than passed the whole
          // object (route params must be serializable) — matches against
          // items/materials/slots, or synthesizes an item from `summary`
          // when itemName matches summary.title (mirrors the source's
          // Object.assign({name:summary.title,...}, summary)).
          final item = _firstWhereOrNull(category.items, (i) => i.name == itemName) ??
              _firstWhereOrNull(category.materials, (i) => i.name == itemName) ??
              _firstWhereOrNull(category.slots, (i) => i.name == itemName) ??
              (category.summary != null && category.summary!.title == itemName
                  ? InventoryItem(
                      name: category.summary!.title,
                      sub: category.summary!.sub,
                      status: category.summary!.status,
                      action: category.summary!.action,
                      info: category.summary!.info,
                    )
                  : null);

          // Mirrors the source's `if (!category || !item) return null;`.
          if (item == null) return const SizedBox.shrink();

          final isService = category.kind == InventoryKind.slots || category.kind == InventoryKind.application;

          return ItemDetailScreen(
            item: item,
            categoryId: category.id,
            isService: isService,
            onBack: () => Navigator.of(context).pop(),
          );
            },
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
        path: AppRoutes.tutoring,
        builder: (context, state) => TutoringScreen(
          onBack: () => Navigator.of(context).pop(),
          onContinue: () => context.push(AppRoutes.tutoringRole),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.tutoringRole,
        builder: (context, state) => TutoringRoleScreen(
          onBack: () => Navigator.of(context).pop(),
          onTutee: () => context.push(AppRoutes.tutoringTutee),
          onTutor: () => context.push(AppRoutes.tutoringTutor),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.tutoringTutee,
        builder: (context, state) => TuteeScreen(onBack: () => Navigator.of(context).pop()),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.tutoringTutor,
        builder: (context, state) => TutorScreen(onBack: () => Navigator.of(context).pop()),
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
          final eventId = state.pathParameters['eventId']!;
          // Unknown id renders nothing, mirroring the source's `if (!event)`.
          return _Resolve<EventItem>(
            load: (repo) => repo.event(eventId),
            builder: (context, event) => EventDetailScreen(
              event: event,
              fromList: state.uri.queryParameters['fromList'] == 'true',
              onBackToList: () => Navigator.of(context).pop(),
              onBackToHome: () => context.go(AppRoutes.home),
            ),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.rateService,
        redirect: (context, state) => state.extra is ToRateItem ? null : AppRoutes.home,
        builder: (context, state) =>
            RateServiceScreen(item: state.extra! as ToRateItem, onBack: () => Navigator.of(context).pop()),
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
        path: AppRoutes.search,
        builder: (context, state) {
          return HomeSearchScreen(
            onBack: () => Navigator.of(context).pop(),
            onOpenService: (service) => openService(context, service),
            onOpenItem: (category, item) =>
                context.push('/inventory/${category.id}/${Uri.encodeComponent(item.name)}'),
            onOpenEvent: (event) =>
                context.push(Uri(path: '/events/${event.id}', queryParameters: const {'fromList': 'true'}).toString()),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.referrals,
        builder: (context, state) => ReferralsScreen(
          webBase: referralWebBase(),
          onBack: () => context.canPop() ? context.pop() : context.go(AppRoutes.profile),
          onSignIn: () => context.go(AppRoutes.auth),
          onTapNotifications: () => context.push(AppRoutes.notifications),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.personalDetails,
        builder: (context, state) => PersonalDetailsScreen(onBack: () => Navigator.of(context).pop()),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.linkedAccounts,
        builder: (context, state) => LinkedAccountsScreen(onBack: () => Navigator.of(context).pop()),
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
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.requestDetail,
        builder: (context, state) => RequestDetailScreen(
          requestId: state.pathParameters['requestId']!,
          onBack: () => Navigator.of(context).pop(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.officerPrintQueue,
        // Convenience only: the server rejects non-officers on every read
        // and action regardless (is_officer()).
        redirect: (context, state) =>
            (context.read<AuthStore>().currentUser?.isOfficer ?? false) ? null : AppRoutes.profile,
        builder: (context, state) => OfficerPrintQueueScreen(onBack: () => Navigator.of(context).pop()),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.officerItemRequests,
        redirect: (context, state) =>
            (context.read<AuthStore>().currentUser?.isOfficer ?? false) ? null : AppRoutes.profile,
        builder: (context, state) => OfficerItemRequestsScreen(onBack: () => Navigator.of(context).pop()),
      ),
      // B5 console. Guards are convenience only: RLS / set_user_role decide.
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.officerConsole,
        redirect: _officersOnly,
        builder: (context, state) => OfficerConsoleScreen(
          onBack: () => Navigator.of(context).pop(),
          onOpen: (id) => context.push('${AppRoutes.officerConsole}/$id'),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.officerStock,
        redirect: _officersOnly,
        builder: (context, state) => OfficerStockScreen(onBack: () => Navigator.of(context).pop()),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.officerSlots,
        redirect: _officersOnly,
        builder: (context, state) => OfficerSlotsScreen(onBack: () => Navigator.of(context).pop()),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.officerEvents,
        redirect: _officersOnly,
        builder: (context, state) => OfficerEventsScreen(onBack: () => Navigator.of(context).pop()),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.officerFaqs,
        redirect: _officersOnly,
        builder: (context, state) => OfficerFaqsScreen(onBack: () => Navigator.of(context).pop()),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.officerMembers,
        redirect: (context, state) =>
            (context.read<AuthStore>().currentUser?.isAdmin ?? false) ? null : AppRoutes.profile,
        builder: (context, state) => OfficerMembersScreen(onBack: () => Navigator.of(context).pop()),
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
      // The Globe Student Program page lives inside the Home branch (so the
      // bar stays visible) but is reached from the center button, so no tab
      // should look selected while it's open (-1 matches no tab).
      bottomNavigationBar: ListenableBuilder(
        listenable: globeProgramOpen,
        builder: (context, _) {
          final onGlobe = globeProgramOpen.value;
          return BottomTabBar(
            currentIndex: onGlobe ? -1 : navigationShell.currentIndex,
            onTap: (index) => navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex),
          );
        },
      ),
    );
  }
}

/// Route page that loads its subject by id from [CatalogRepository] before
/// showing it. Loading and error states keep a Back button so a student is
/// never stranded; `live` reloads quietly on inventory changes. A missing
/// subject (deleted/stale id) renders nothing.
class _Resolve<T extends Object> extends StatefulWidget {
  const _Resolve({required this.load, required this.builder, this.live = false});

  final Future<T?> Function(CatalogRepository repo) load;
  final Widget Function(BuildContext context, T value) builder;
  final bool live;

  @override
  State<_Resolve<T>> createState() => _ResolveState<T>();
}

class _ResolveState<T extends Object> extends State<_Resolve<T>> {
  late final CatalogRepository _repo = context.read<CatalogRepository>();
  late final Stream<void>? _changes = widget.live ? _repo.inventoryChanges() : null;

  Widget _frame(BuildContext context, Widget body) => Screen(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.md),
              child: AppBackButton(onPressed: () => Navigator.of(context).maybePop()),
            ),
            Expanded(child: Center(child: body)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return LoadBuilder<T?>(
      load: () => widget.load(_repo),
      reloadOn: _changes,
      loading: _frame(context, const LoadingView()),
      errorBuilder: (context, error, retry) => _frame(context, ErrorView(error: error, onRetry: retry)),
      builder: (context, value) => value == null ? const SizedBox.shrink() : widget.builder(context, value),
    );
  }
}

/// Route guard for officer screens (convenience only — the server checks
/// `is_officer()` on every read and write).
String? _officersOnly(BuildContext context, GoRouterState state) =>
    (context.read<AuthStore>().currentUser?.isOfficer ?? false) ? null : AppRoutes.profile;
