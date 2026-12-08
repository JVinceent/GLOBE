import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'events/event_card.dart';
import '../data/repositories/catalog_repository.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/back_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/load_builder.dart';
import '../widgets/screen.dart';

enum _EventFilter {
  all('All', null),
  announcements('Announcements', Icons.campaign_outlined),
  events('Events', Icons.event_outlined),
  past('Past', Icons.history_outlined);

  const _EventFilter(this.label, this.icon);
  final String label;
  final IconData? icon;
}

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
class EventsListScreen extends StatefulWidget {
  const EventsListScreen({
    super.key,
    required this.onBack,
    required this.onOpenEvent,
    this.now = DateTime.now,
  });

  final VoidCallback onBack;
  final ValueChanged<EventItem> onOpenEvent;

  /// Injectable clock for deterministic testing of the "Past" filter.
  final DateTime Function() now;

  @override
  State<EventsListScreen> createState() => _EventsListScreenState();
}

class _EventsListScreenState extends State<EventsListScreen> {
  static const _months = {
    'january': 1,
    'february': 2,
    'march': 3,
    'april': 4,
    'may': 5,
    'june': 6,
    'july': 7,
    'august': 8,
    'september': 9,
    'october': 10,
    'november': 11,
    'december': 12,
  };

  _EventFilter _filter = _EventFilter.all;

  static DateTime? _parseDate(String raw) {
    final match = RegExp(r'^([A-Za-z]+)\s+(\d{1,2}),\s*(\d{4})$').firstMatch(raw.trim());
    if (match == null) return null;
    final month = _months[match.group(1)!.toLowerCase()];
    final day = int.tryParse(match.group(2)!);
    final year = int.tryParse(match.group(3)!);
    if (month == null || day == null || year == null) return null;
    return DateTime(year, month, day);
  }

  bool _isPast(EventItem event) {
    final parsed = _parseDate(event.date);
    if (parsed == null) return false;
    final current = widget.now();
    final today = DateTime(current.year, current.month, current.day);
    return parsed.isBefore(today);
  }

  List<EventItem> _applyFilter(List<EventItem> all) => switch (_filter) {
        _EventFilter.all => all,
        _EventFilter.announcements => all.where((e) => e.badge.toLowerCase().contains('announcement')).toList(),
        _EventFilter.events => all.where((e) => !e.badge.toLowerCase().contains('announcement')).toList(),
        _EventFilter.past => all.where(_isPast).toList(),
      };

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
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.md, bottom: AppSpacing.md),
            child: Row(
              children: [
                AppBackButton(onPressed: widget.onBack, semanticLabel: 'Back to Home'),
                const SizedBox(width: 12),
                Text('All Events', style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary)),
              ],
            ),
          ),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
              children: [
                for (final (i, filter) in _EventFilter.values.indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  _EventFilterChip(
                    label: filter.label,
                    icon: filter.icon,
                    selected: _filter == filter,
                    onTap: () => setState(() => _filter = filter),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: LoadBuilder(
              load: context.read<CatalogRepository>().events,
              builder: (context, events) {
                final filtered = _applyFilter(events);
                if (filtered.isEmpty) {
                  return const EmptyState(
                    title: 'No matching posts',
                    subtitle: 'Nothing to show under this filter right now.',
                  );
                }
                return Column(
                  children: [
                    for (final (i, event) in filtered.indexed) ...[
                      if (i > 0) const SizedBox(height: 10),
                      EventCard(event: event, onPressed: () => widget.onOpenEvent(event), variant: EventCardVariant.full),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EventFilterChip extends StatelessWidget {
  const _EventFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final fg = selected ? Colors.white : colors.textSecondary;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
        decoration: BoxDecoration(
          color: selected ? colors.blueLight : colors.surface2,
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: fg),
              const SizedBox(width: 5),
            ],
            Text(label, style: AppFont.interSemiBold(fontSize: AppFontSize.sm, color: fg)),
          ],
        ),
      ),
    );
  }
}
