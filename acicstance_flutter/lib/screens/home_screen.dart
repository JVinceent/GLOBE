import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/repositories/catalog_repository.dart';
import '../models/models.dart';
import '../widgets/load_builder.dart';
import '../widgets/screen.dart';
import '../widgets/section_header.dart';
import '../widgets/tab_header.dart';
import 'home/events_section.dart';
import 'home/greeting_card.dart';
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
    return Screen(
      scroll: true,
      bottom: false,
      controller: _scrollController,
      // The shell extends the body under the tab bar, and Scaffold reports the
      // bar's height as the bottom padding here. Add a little more so "Back to
      // Top" clears the raised center button instead of sitting behind it.
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TabHeader(onTapNotifications: widget.onTapNotifications, onTapSearch: widget.onTapSearch),
          Reveal(
            fromY: 14,
            delay: 140,
            child: const GreetingCard(),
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
