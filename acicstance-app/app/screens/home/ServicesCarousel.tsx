import React, { useRef, useState } from 'react';
import { NativeScrollEvent, NativeSyntheticEvent, ScrollView, StyleSheet, View, useWindowDimensions } from 'react-native';
import { useTheme } from '../../theme';
import { ServiceCard } from '../../components/ServiceCard';
import type { Service } from '../../data/types';
import { SERVICE_ICONS } from './icons';

interface ServicesCarouselProps {
  services: Service[];
  onOpen: (index: number) => void;
}

/** Ports `#carousel` + `#dots` (~line 1107-1108) — one full-width service
 * card per "page", swipeable, with a pagination dot per service. The active
 * dot tracks the closest card to the current scroll offset, same as the
 * source's scroll listener (`carousel.addEventListener('scroll', ...)`). */
export function ServicesCarousel({ services, onOpen }: ServicesCarouselProps) {
  const { colors, spacing } = useTheme();
  const { width: windowWidth } = useWindowDimensions();
  const cardWidth = windowWidth - spacing.xxl * 2;
  const [activeIndex, setActiveIndex] = useState(0);
  const scrollRef = useRef<ScrollView>(null);

  const handleScroll = (e: NativeSyntheticEvent<NativeScrollEvent>) => {
    const offset = e.nativeEvent.contentOffset.x;
    const index = Math.round(offset / (cardWidth + spacing.lg));
    const clamped = Math.max(0, Math.min(services.length - 1, index));
    setActiveIndex((prev) => (prev === clamped ? prev : clamped));
  };

  return (
    <View>
      <ScrollView
        ref={scrollRef}
        horizontal
        showsHorizontalScrollIndicator={false}
        snapToInterval={cardWidth + spacing.lg}
        decelerationRate="fast"
        contentContainerStyle={{ paddingHorizontal: spacing.xxl, gap: spacing.lg }}
        onScroll={handleScroll}
        scrollEventThrottle={32}
      >
        {services.map((service, i) => (
          <ServiceCard key={service.id} service={service} icon={SERVICE_ICONS[service.id]} width={cardWidth} onPress={() => onOpen(i)} />
        ))}
      </ScrollView>
      <View style={[styles.dots, { paddingTop: spacing.lg, paddingBottom: spacing.xxl - 8 }]}>
        {services.map((service, i) => (
          <View
            key={service.id}
            style={[
              styles.dot,
              {
                width: i === activeIndex ? 16 : 6,
                backgroundColor: i === activeIndex ? colors.blueLight : colors.border,
                borderRadius: i === activeIndex ? 3 : 999,
              },
            ]}
          />
        ))}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  dots: { flexDirection: 'row', justifyContent: 'center', gap: 6 },
  dot: { height: 6 },
});
