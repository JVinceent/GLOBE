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

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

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
            height: 240,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg + 4),
              itemCount: events.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final event = events[i];
                return EventCard(event: event, onPressed: () => onOpen(event));
              },
            ),
          ),
        ],
      ),
    );
  }
}
