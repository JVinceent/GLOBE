import React from 'react';
import { ScrollView, View } from 'react-native';
import { useTheme } from '../../theme';
import { SectionHeader } from '../../components/SectionHeader';
import { EventCard } from '../events/EventCard';
import type { EventItem } from '../../data/types';

interface EventsSectionProps {
  events: EventItem[];
  onOpen: (event: EventItem) => void;
  onViewMore: () => void;
}

/** Ports `.events-section` ("Check This Out", ~line 1110) — a solid
 * brand-blue promo module (same visual weight as the points card), holding a
 * horizontally-scrolling row of event cards. The card itself (`EventCard`,
 * `variant="carousel"`) is shared with Phase 15's All Events list — the
 * source's own `.event-card.full` override (~line 454) reuses the exact
 * same card, just stretched to full width. */
export function EventsSection({ events, onOpen, onViewMore }: EventsSectionProps) {
  const { colors, spacing, radii } = useTheme();

  return (
    <View style={{ marginHorizontal: spacing.xxl, backgroundColor: colors.blueDeep, borderRadius: radii.md, paddingVertical: spacing.lg, paddingBottom: spacing.xl }}>
      <SectionHeader title="Check This Out" variant="small" actionLabel="View More" onAction={onViewMore} onTint />
      <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: spacing.lg + 4, gap: 12 }}>
        {events.map((event) => (
          <EventCard key={event.id} event={event} onPress={() => onOpen(event)} variant="carousel" />
        ))}
      </ScrollView>
    </View>
  );
}
