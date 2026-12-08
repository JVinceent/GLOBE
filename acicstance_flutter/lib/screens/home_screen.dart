import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/fixture_data/rewards.dart' as rewards_fixture; // points: B6
import '../data/repositories/catalog_repository.dart';
import '../models/models.dart';
import '../state/notifications_store.dart';
import '../theme/app_theme.dart';
import '../widgets/load_builder.dart';
import '../widgets/screen.dart';
import '../widgets/section_header.dart';
import 'home/events_section.dart';
import 'home/points_card.dart';
import 'home/icons.dart';
import 'home/quick_access.dart';
import 'home/reveal.dart';
import 'home/rewards_footer.dart';
import 'home/services_carousel.dart';
 
/// Phase 4 — Home Shell.
///
/// Ports INDEX.HTML's `#homeView` + `#homeTopStrip` (~line 1063): the top
/// brand strip, aCICSt Points card, Quick Access grid, Services carousel,
/// and "Check This Out" events module, via acicstance-app's
/// `app/screens/Home.tsx`. Home is not a landing page — every card here is
/// an entry point into a screen a later phase builds (Inventory, Rewards,
/// FAQs, each service, Services directory, Events).
///
/// Stateful (rather than the original Stateless) purely to own the
/// [ScrollController] the new "Get aCICSt Rewards!" banner/footer's
/// "Back to Top" action needs — everything else here is unchanged.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onGoToRewards,
    required this.onGoToInventory,
    required this.onGoToFaqs,
    required this.onGoToServicesDirectory,
    required this.onOpenService,
    required this.onOpenEvent,
    required this.onGoToEventsList,
    this.onGoToHistory,
    this.onTapSearch,
    this.onTapNotifications,
  });
 
  final VoidCallback onGoToRewards;
  final VoidCallback onGoToInventory;
  final VoidCallback onGoToFaqs;
  final VoidCallback onGoToServicesDirectory;
 
  /// Shared by the carousel AND the All Services directory (Phase 8) — same
  /// destination from either entry point. Passes the [Service] itself (not
  /// its index): officers can reorder or hide services server-side.
  final ValueChanged<Service> onOpenService;
 
  /// `fromList: false` — opened directly from Home's own "Check This Out"
  /// row, not the All Events list (Phase 15's `fromList` back-target param).
  final ValueChanged<EventItem> onOpenEvent;
  final VoidCallback onGoToEventsList;

  /// Quick Access "History" shortcut — opens Activity History. Falls back to
  /// [onGoToRewards] only if omitted by legacy callers.
  final VoidCallback? onGoToHistory;

  /// Global search button in the top strip, left of the notification bell.
  final VoidCallback? onTapSearch;

  /// Notification bell in the top strip, upper-right, aligned with the logo.
  /// Optional since no dedicated notifications screen exists yet — pass a
  /// callback once one does.
  final VoidCallback? onTapNotifications;
 
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
 
class _HomeScreenState extends State<HomeScreen> {
  final _scrollController = ScrollController();
 
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
 
  void _backToTop() {
    _scrollController.animateTo(0, duration: const Duration(milliseconds: 400), curve: Curves.easeOut);
  }
 
  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final affordableRewards = rewards_fixture.redeemOptions
        .where((opt) => rewards_fixture.userPoints >= opt.costPts)
        .length;
 
    return Screen(
      scroll: true,
      bottom: false,
      controller: _scrollController,
      padding: const EdgeInsets.only(bottom: 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Reveal(
            fromY: -8,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.xl, bottom: 22),
              child: Row(
                children: [
                  Image.asset('assets/brand/logo-mark.png', width: 26, height: 26, fit: BoxFit.contain),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'aCICStance Corner',
                      style: AppFont.poppinsBold(fontSize: AppFontSize.md, color: colors.textPrimary),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: 'Search',
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: widget.onTapSearch,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(Icons.search_rounded, color: colors.blueLight, size: 22),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Consumer<NotificationsStore>(
                    builder: (context, notificationsStore, _) {
                      final unreadCount = notificationsStore.unreadCount;
                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: widget.onTapNotifications,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                NotificationBellIcon(color: colors.blueLight, size: 22),
                                if (unreadCount > 0)
                                  Positioned(
                                    top: -4,
                                    right: -6,
                                    child: NotificationBadge(count: unreadCount),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          Reveal(
            fromY: 14,
            delay: 140,
            child: PointsCard(
              points: rewards_fixture.userPoints,
              rewardsAvailable: affordableRewards,
              onPressed: widget.onGoToRewards,
            ),
          ),
          Reveal(
            fromY: 6,
            delay: 220,
            child: const SectionHeader(title: 'Quick Access', variant: SectionHeaderVariant.small),
          ),
          Reveal(
            fromY: 14,
            delay: 260,
            child: QuickAccess(
              onInventory: widget.onGoToInventory,
              onHistory: widget.onGoToHistory ?? widget.onGoToRewards,
              onFaqs: widget.onGoToFaqs,
            ),
          ),
          Reveal(
            fromY: 6,
            delay: 300,
            child: SectionHeader(
              title: 'Services',
              variant: SectionHeaderVariant.small,
              actionLabel: 'View More Services',
              onAction: widget.onGoToServicesDirectory,
            ),
          ),
          Reveal(
            fromX: 24,
            delay: 340,
            child: LoadBuilder<List<Service>>(
              load: context.read<CatalogRepository>().services,
              builder: (context, services) =>
                  ServicesCarousel(services: services, onOpen: (i) => widget.onOpenService(services[i])),
            ),
          ),
          Reveal(
            fromX: 20,
            delay: 380,
            child: LoadBuilder<List<EventItem>>(
              load: context.read<CatalogRepository>().events,
              builder: (context, events) => EventsSection(
                events: events,
                onOpen: widget.onOpenEvent,
                onViewMore: widget.onGoToEventsList,
              ),
            ),
          ),
          Reveal(
            fromY: 6,
            delay: 420,
            child: RewardsFooter(onOpenRewards: widget.onGoToRewards, onBackToTop: _backToTop),
          ),
        ],
      ),
    );
  }
}