import React from 'react';
import { Image, Pressable, StyleSheet, Text, View } from 'react-native';
import { useTheme } from '../../theme';
import { ChevronRightIcon } from '../home/icons';
import type { EventItem } from '../../data/types';

interface EventCardProps {
  event: EventItem;
  onPress: () => void;
  /** 'carousel' matches `.event-card` (Home's fixed-width "Check This Out"
   * row, Phase 4); 'full' matches `.event-card.full` (~line 454) — the
   * source reuses the exact same card, just overriding `flex`/`width` to
   * stretch it to 100%, so this is the same `ServiceCard`-style variant
   * extension Phase 11 used for Free Printing's hero. Extracted out of
   * `home/EventsSection.tsx` (which originally inlined this) so Home's
   * carousel and this phase's All Events list share one implementation. */
  variant?: 'carousel' | 'full';
}

export function EventCard({ event, onPress, variant = 'carousel' }: EventCardProps) {
  const { colors, radii, shadows, font, fontSize } = useTheme();
  const isFull = variant === 'full';

  return (
    <Pressable
      onPress={onPress}
      style={[styles.card, !isFull && styles.carouselWidth, isFull && styles.fullWidth, shadows.card, { backgroundColor: colors.surface, borderRadius: radii.md }]}
    >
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
  card: { height: 240, overflow: 'hidden' },
  carouselWidth: { width: 210 },
  fullWidth: { width: '100%' },
  image: { height: '40%' },
  imageFill: { width: '100%', height: '100%' },
  body: { flex: 1, padding: 14 },
  badge: { alignSelf: 'flex-start', borderWidth: 1, borderRadius: 999, paddingVertical: 3, paddingHorizontal: 8, marginBottom: 9 },
  foot: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', marginTop: 'auto', paddingTop: 11 },
});
