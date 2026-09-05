import 'package:flutter/material.dart';
import '../../models/event.dart';
import '../../theme/app_theme.dart';
import '../../widgets/section_header.dart';
import '../events/event_card.dart';
 
/// Ports `.events-section` ("Check This Out", ~line 1110) — a solid
/// brand-blue promo module (same visual weight as the points card), holding
/// a horizontally-scrolling row of event cards, via acicstance-app's
/// `app/screens/home/EventsSection.tsx`.
class EventsSection extends StatelessWidget {
  const EventsSection({super.key, required this.events, required this.onOpen, required this.onViewMore});
 
  final List<EventItem> events;
  final ValueChanged<EventItem> onOpen;
  final VoidCallback onViewMore;
 
  // The section's own outer margin (below) plus the ListView's inner
  // padding both eat into the available width before any card is laid
  // out — both have to be subtracted to get the true space a card can
  // occupy. `_gap` is the separator between cards.
  static const _listPadding = AppSpacing.lg + 4; // matches the ListView's own horizontal padding
  static const _gap = 12.0;
 
  /// Sized so exactly one card is fully visible per "page" with the next
  /// one peeking in by 1/8 of its own width — a plain ListView (not a
  /// PageView) shows whatever partial width remains at the viewport edge
  /// for free, so getting that ratio right is just a matter of picking the
  /// right card width.
  double _cardWidth(double screenWidth) {
    final viewportWidth = screenWidth - AppSpacing.xxl * 2; // this section's own outer margin
    // viewportWidth = listPadding + cardWidth + gap + cardWidth/8
    return (viewportWidth - _listPadding * 2 - _gap) / 1.125;
  }
 
  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final cardWidth = _cardWidth(MediaQuery.sizeOf(context).width);
 
    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
      padding: EdgeInsets.symmetric(vertical: AppSpacing.lg).copyWith(bottom: AppSpacing.xl),
      decoration: BoxDecoration(color: colors.blueDeep, borderRadius: BorderRadius.circular(AppRadii.md)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Check This Out',
            variant: SectionHeaderVariant.small,
            actionLabel: 'View More',
            onAction: onViewMore,
            onTint: true,
          ),
          SizedBox(
            height: 270,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: _listPadding),
              itemCount: events.length,
              separatorBuilder: (context, index) => const SizedBox(width: _gap),
              itemBuilder: (context, i) {
                final event = events[i];
                return EventCard(event: event, onPressed: () => onOpen(event), width: cardWidth);
              },
            ),
          ),
        ],
      ),
    );
  }
}