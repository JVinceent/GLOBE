import 'package:flutter/material.dart';
import '../../models/event.dart';
import '../../theme/app_theme.dart';
import '../home/icons.dart';

enum EventCardVariant { carousel, full }

/// Ports `.event-card` (+ `.event-card.full` ~line 454) — the source reuses
/// the exact same card, just overriding flex/width to stretch it to 100%,
/// via acicstance-app's `app/screens/events/EventCard.tsx`. Shared between
/// Home's "Check This Out" carousel (Phase 4) and the All Events list
/// (Phase 15).
class EventCard extends StatelessWidget {
  const EventCard({super.key, required this.event, required this.onPressed, this.variant = EventCardVariant.carousel});

  final EventItem event;
  final VoidCallback onPressed;
  final EventCardVariant variant;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;
    final isFull = variant == EventCardVariant.full;

    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: isFull ? double.infinity : 210,
        height: 240,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadii.md),
          boxShadow: theme.shadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 96, // 40% of 240
              child: Container(
                color: colors.surface2,
                child: event.imageAsset != null
                    ? Image.asset(event.imageAsset!, fit: BoxFit.cover)
                    : null,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 8),
                      margin: const EdgeInsets.only(bottom: 9),
                      decoration: BoxDecoration(
                        color: const Color(0x1F38C4F0),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: const Color(0x4038C4F0)),
                      ),
                      child: Text(
                        event.badge.toUpperCase(),
                        style: AppFont.interBold(fontSize: 10, color: colors.blueLight).copyWith(letterSpacing: 0.5),
                      ),
                    ),
                    Text(
                      event.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppFont.poppinsBold(fontSize: AppFontSize.md, color: colors.textPrimary)
                          .copyWith(height: 1.25),
                    ),
                    const SizedBox(height: 5),
                    Expanded(
                      child: Text(
                        event.desc,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppFont.interRegular(fontSize: AppFontSize.base - 1, color: colors.textSecondary)
                            .copyWith(height: 1.4),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(event.date, style: AppFont.interBold(fontSize: 10.5, color: colors.textTertiary)),
                          ChevronRightIcon(color: colors.blueLight, size: 12),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
