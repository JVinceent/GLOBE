import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'events/event_card.dart';
import '../data/repositories/catalog_repository.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/back_button.dart';
import '../widgets/load_builder.dart';
import '../widgets/screen.dart';

/// Phase 15 — All Events.
///
/// Ports INDEX.HTML's `#eventsListView` (~line 1618): the full-width event
/// list reached from Home's "Check This Out" → "View More" — the same
/// `events` fixture Home's carousel uses, rendered via [EventCard]'s
/// `full` variant (the source's own `.event-card.full` override of the
/// exact same card, ~line 454), via acicstance-app's
/// `app/screens/EventsList.tsx`.
///
/// Single entry point (only reachable from Home), so the back button
/// always lands on Home ([onBack] wired to `context.go(AppRoutes.home)` by
/// the router) — no `fromHome`-style branch needed here, unlike Hygiene/
/// Reviewer Hub/Academic Contest/DRRM. Opening an event from here always
/// passes `fromList: true` so Event Detail's own back button returns HERE,
/// not Home — see `event_detail_screen.dart`'s doc comment.
class EventsListScreen extends StatelessWidget {
  const EventsListScreen({super.key, required this.onBack, required this.onOpenEvent});

  final VoidCallback onBack;
  final ValueChanged<EventItem> onOpenEvent;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return Screen(
      scroll: true,
      top: true,
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.md, bottom: AppSpacing.lg),
            child: Row(
              children: [
                AppBackButton(onPressed: onBack, semanticLabel: 'Back to Home'),
                const SizedBox(width: 12),
                Text('All Events', style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary)),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: LoadBuilder(
              load: context.read<CatalogRepository>().events,
              builder: (context, events) => Column(
                children: [
                  for (final (i, event) in events.indexed) ...[
                    if (i > 0) const SizedBox(height: 10),
                    EventCard(event: event, onPressed: () => onOpenEvent(event), variant: EventCardVariant.full),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
