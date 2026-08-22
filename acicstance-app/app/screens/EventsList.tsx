import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { useNavigation } from '@react-navigation/native';
import type { NativeStackNavigationProp } from '@react-navigation/native-stack';
import { useTheme } from '../theme';
import { Screen } from '../components/Screen';
import { BackButton } from '../components/BackButton';
import { events } from '../data/fixtures/events';
import { EventCard } from './events/EventCard';
import type { RootStackParamList } from '../navigation/types';
import type { EventItem } from '../data/types';

/**
 * Phase 15 — All Events.
 *
 * Ports INDEX.HTML's `#eventsListView` (~line 1618): the full-width event
 * list reached from Home's "Check This Out" → "View More" (`eventsViewMoreBtn`
 * / `openEventsList()`, ~line 3558-3576) — the same `events` fixture Home's
 * carousel uses, rendered via `EventCard`'s `variant="full"` (the source's
 * own `.event-card.full` override of the exact same card, ~line 454).
 *
 * Single entry point (only reachable from Home), so the back button always
 * lands on Home (`closeEventsList()`, ~line 3577-3581, unconditionally
 * calls `showShellView('homeView','navHome')` — no `fromHome`-style branch
 * needed here, unlike Hygiene/Reviewer Hub/Academic Contest/DRRM).
 */
export function EventsListScreen() {
  const { colors, spacing, font, fontSize } = useTheme();
  const navigation = useNavigation<NativeStackNavigationProp<RootStackParamList>>();

  const openEvent = (event: EventItem) => navigation.navigate('EventDetail', { eventId: event.id, fromList: true });

  return (
    <Screen scroll edges={['top']} contentStyle={{ paddingBottom: 26 }}>
      <View style={[styles.header, { paddingHorizontal: spacing.xxl, paddingTop: spacing.md, paddingBottom: spacing.lg }]}>
        <BackButton onPress={() => navigation.popToTop()} accessibilityLabel="Back to Home" />
        <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.xl, color: colors.textPrimary }}>
          All Events
        </Text>
      </View>

      <View style={{ paddingHorizontal: spacing.xxl, gap: 10 }}>
        {events.map((event) => (
          <EventCard key={event.id} event={event} onPress={() => openEvent(event)} variant="full" />
        ))}
      </View>
    </Screen>
  );
}

const styles = StyleSheet.create({
  header: { flexDirection: 'row', alignItems: 'center', gap: 12 },
});
