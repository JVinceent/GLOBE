import React from 'react';
import { Image, Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { useTheme } from '../../theme';
import { SectionHeader } from '../../components/SectionHeader';
import type { EventItem } from '../../data/types';
import { ChevronRightIcon } from './icons';

interface EventsSectionProps {
  events: EventItem[];
  onOpen: (event: EventItem) => void;
  onViewMore: () => void;
}

/** Ports `.events-section` ("Check This Out", ~line 1110) — a solid
 * brand-blue promo module (same visual weight as the points card), holding a
 * horizontally-scrolling row of event cards. */
export function EventsSection({ events, onOpen, onViewMore }: EventsSectionProps) {
  const { colors, spacing, radii } = useTheme();

  return (
    <View style={{ marginHorizontal: spacing.xxl, backgroundColor: colors.blueDeep, borderRadius: radii.md, paddingVertical: spacing.lg, paddingBottom: spacing.xl }}>
      <SectionHeader title="Check This Out" variant="small" actionLabel="View More" onAction={onViewMore} onTint />
      <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: spacing.lg + 4, gap: 12 }}>
        {events.map((event) => (
          <EventCard key={event.id} event={event} onPress={() => onOpen(event)} />
        ))}
      </ScrollView>
    </View>
  );
}

function EventCard({ event, onPress }: { event: EventItem; onPress: () => void }) {
  const { colors, radii, shadows, font, fontSize } = useTheme();

  return (
    <Pressable onPress={onPress} style={[styles.card, shadows.card, { backgroundColor: colors.surface, borderRadius: radii.md }]}>
      <View style={[styles.image, { backgroundColor: colors.surface2 }]}>
        {event.image ? <Image source={event.image} style={styles.imageFill} resizeMode="cover" /> : null}
      </View>
      <View style={styles.body}>
        <View style={[styles.badge, { backgroundColor: 'rgba(56,196,240,0.12)', borderColor: 'rgba(56,196,240,0.25)' }]}>
          <Text style={{ fontFamily: font.interBold, fontSize: 10, color: colors.blueLight, textTransform: 'uppercase', letterSpacing: 0.5 }}>
            {event.badge}
          </Text>
        </View>
        <Text numberOfLines={2} style={{ fontFamily: font.poppinsBold, fontSize: fontSize.md, color: colors.textPrimary, lineHeight: fontSize.md * 1.25, marginBottom: 5 }}>
          {event.name}
        </Text>
        <Text numberOfLines={2} style={{ fontFamily: font.interRegular, fontSize: fontSize.base - 1, color: colors.textSecondary, lineHeight: (fontSize.base - 1) * 1.4 }}>
          {event.desc}
        </Text>
        <View style={styles.foot}>
          <Text style={{ fontFamily: font.interBold, fontSize: 10.5, color: colors.textTertiary }}>{event.date}</Text>
          <ChevronRightIcon color={colors.blueLight} size={12} />
        </View>
      </View>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  card: { width: 210, height: 240, overflow: 'hidden' },
  image: { height: '40%' },
  imageFill: { width: '100%', height: '100%' },
  body: { flex: 1, padding: 14 },
  badge: { alignSelf: 'flex-start', borderWidth: 1, borderRadius: 999, paddingVertical: 3, paddingHorizontal: 8, marginBottom: 9 },
  foot: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', marginTop: 'auto', paddingTop: 11 },
});
