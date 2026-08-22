import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { useNavigation, useRoute } from '@react-navigation/native';
import type { NativeStackNavigationProp } from '@react-navigation/native-stack';
import type { RouteProp } from '@react-navigation/native';
import { useTheme } from '../theme';
import { Screen } from '../components/Screen';
import { BackButton } from '../components/BackButton';
import { events } from '../data/fixtures/events';
import type { RootStackParamList } from '../navigation/types';

type EventDetailRouteProp = RouteProp<RootStackParamList, 'EventDetail'>;

/**
 * Phase 15 — Event Detail.
 *
 * Ports INDEX.HTML's `#eventDetailView` (~line 1631)/`openEventDetail()`
 * (~line 3528-3546): badge, description, and a Date/Time/Location row list,
 * ending in the source's own placeholder disclaimer (`.placeholder-note`,
 * ~line 1646 — "Event details shown are examples for this prototype — real
 * schedules and locations come later."). The title is dynamic (the source
 * sets `#eventDetailTitle`'s `textContent` to `ev.name`, unlike every other
 * drill-down screen's static `fb-title`).
 *
 * Reachable two ways with genuinely DIFFERENT return behavior, per
 * Migration.md — `fromList` (`eventDetailReturnTo`, ~line 3525/3529):
 * `true` when opened from the All Events list (closes back to that list —
 * a plain `goBack()`, since Events List is guaranteed the immediate stack
 * parent then), `false` when opened directly from Home's "Check This Out"
 * row (closes back to Home via `popToTop()`, matching the source's
 * unconditional `showShellView('homeView','navHome')`). This is the
 * inverse of the `fromHome` pattern Phases 13/14 use (there, `true` means
 * "go to Home"; here `true` means "go to the list").
 */
export function EventDetailScreen() {
  const { colors, spacing, shadows, font, fontSize } = useTheme();
  const navigation = useNavigation<NativeStackNavigationProp<RootStackParamList>>();
  const { eventId, fromList } = useRoute<EventDetailRouteProp>().params;
  const event = events.find((e) => e.id === eventId);

  if (!event) return null;

  const handleBack = () => {
    if (fromList) navigation.goBack();
    else navigation.popToTop();
  };

  return (
    <Screen scroll edges={['top']} contentStyle={{ paddingBottom: 26 }}>
      <View style={[styles.header, { paddingHorizontal: spacing.xxl, paddingTop: spacing.md, paddingBottom: spacing.lg }]}>
        <BackButton onPress={handleBack} />
        <Text style={[styles.title, { fontFamily: font.poppinsExtraBold, fontSize: fontSize.xl, color: colors.textPrimary }]}>
          {event.name}
        </Text>
      </View>

      <View style={{ paddingHorizontal: spacing.xxl, gap: 14 }}>
        <View style={[styles.badge, { backgroundColor: 'rgba(56,196,240,0.12)', borderColor: 'rgba(56,196,240,0.25)' }]}>
          <Text style={{ fontFamily: font.interBold, fontSize: 10, color: colors.blueLight, textTransform: 'uppercase', letterSpacing: 0.5 }}>
            {event.badge}
          </Text>
        </View>

        <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.base, color: colors.textSecondary, lineHeight: fontSize.base * 1.55 }}>
          {event.desc}
        </Text>

        <View style={[shadows.card, { backgroundColor: colors.surface, borderRadius: 14, paddingHorizontal: 18 }]}>
          <DetailRow k="Date" v={event.date} isLast={false} />
          <DetailRow k="Time" v={event.time} isLast={false} />
          <DetailRow k="Location" v={event.location} isLast={true} />
        </View>

        <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.sm, color: colors.textTertiary, lineHeight: fontSize.sm * 1.4 }}>
          Event details shown are examples for this prototype — real schedules and locations come later.
        </Text>
      </View>
    </Screen>
  );
}

function DetailRow({ k, v, isLast }: { k: string; v: string; isLast: boolean }) {
  const { colors, font, fontSize } = useTheme();
  return (
    <View style={[styles.detailRow, { paddingVertical: 11 }, !isLast && { borderBottomWidth: 1, borderBottomColor: colors.border }]}>
      <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.base, color: colors.textSecondary }}>{k}</Text>
      <Text style={{ fontFamily: font.interBold, fontSize: fontSize.base, color: colors.textPrimary }}>{v}</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  header: { flexDirection: 'row', alignItems: 'center', gap: 12 },
  title: { flex: 1, minWidth: 0 },
  badge: { alignSelf: 'flex-start', borderWidth: 1, borderRadius: 999, paddingVertical: 3, paddingHorizontal: 8 },
  detailRow: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
});
