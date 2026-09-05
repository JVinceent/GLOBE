import 'package:flutter/material.dart';
import '../data/fixtures/events.dart' as events_fixture;
import '../data/fixtures/rewards.dart' as rewards_fixture;
import '../data/fixtures/services.dart' as services_fixture;
import '../models/event.dart';
import '../theme/app_theme.dart';
import '../widgets/screen.dart';
import '../widgets/section_header.dart';
import 'home/events_section.dart';
import 'home/points_card.dart';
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
  });
 
  final VoidCallback onGoToRewards;
  final VoidCallback onGoToInventory;
  final VoidCallback onGoToFaqs;
  final VoidCallback onGoToServicesDirectory;
 
  /// Ports `openServiceByIndex()` (~line 1887): shared by the carousel AND
  /// the All Services directory (Phase 8) — same index, same destination,
  /// per Migration.md Phase 8's "same destination from either entry point"
  /// rule.
  final ValueChanged<int> onOpenService;
 
  /// `fromList: false` — opened directly from Home's own "Check This Out"
  /// row, not the All Events list (Phase 15's `fromList` back-target param).
  final ValueChanged<EventItem> onOpenEvent;
  final VoidCallback onGoToEventsList;
 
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
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: 6, bottom: 10),
              child: Row(
                children: [
                  Image.asset('assets/brand/logo-mark.png', width: 26, height: 26, fit: BoxFit.contain),
                  const SizedBox(width: 9),
                  Text(
                    'aCICStance Corner',
                    style: AppFont.poppinsBold(fontSize: AppFontSize.md, color: colors.textPrimary),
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
              onRewardHistory: widget.onGoToRewards,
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
            child: ServicesCarousel(services: services_fixture.services, onOpen: widget.onOpenService),
          ),
          Reveal(
            fromX: 20,
            delay: 380,
            child: EventsSection(
              events: events_fixture.events,
              onOpen: widget.onOpenEvent,
              onViewMore: widget.onGoToEventsList,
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