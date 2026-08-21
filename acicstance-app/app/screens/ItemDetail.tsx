import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import Svg, { Circle, Line } from 'react-native-svg';
import { useNavigation, useRoute } from '@react-navigation/native';
import type { NativeStackNavigationProp } from '@react-navigation/native-stack';
import type { RouteProp } from '@react-navigation/native';
import { useTheme } from '../theme';
import { Screen } from '../components/Screen';
import { BackButton } from '../components/BackButton';
import { Button } from '../components/Button';
import { StatusPill } from '../components/StatusPill';
import { showToast } from '../state/toastStore';
import { inventoryCategories } from '../data/fixtures/inventory';
import { DetailList } from './inventory/DetailRow';
import { ProtoNote } from './inventory/ProtoNote';
import type { RootStackParamList } from '../navigation/types';
import type { InventoryAction, InventoryItem } from '../data/types';

type ItemDetailNavigationProp = NativeStackNavigationProp<RootStackParamList>;
type ItemDetailRouteProp = RouteProp<RootStackParamList, 'ItemDetail'>;

/** Ports `invPerformAction()`'s message map (~line 3452) verbatim — every
 * current action still just shows a prototype toast, never a real
 * transaction, queue, reservation, or notification. */
const ACTION_MESSAGES: Partial<Record<InventoryAction, (name: string) => string>> = {
  Borrow: (name) => `Borrow request sent for ${name} — pick it up at the CICS help desk.`,
  Request: (name) => `Request sent for ${name} — you'll be notified once it's ready for pickup.`,
  Reserve: (name) => `${name} reserved — you'll get a reminder before your slot.`,
  'Reserve Printing Slot': () => 'Printing slot reserved — see you at 2:30 PM.',
  'Reserve Binding Slot': () => 'Binding slot reserved — bring your printed manuscript.',
  'Reserve Tutoring Slot': () => 'Tutoring slot reserved — a volunteer tutor will confirm shortly.',
  'Join Queue': (name) => `Added to the queue for ${name} — you'll be notified when a slot opens.`,
  'Notify Me': (name) => `You'll be notified when ${name} is available again.`,
  'Request Support': () => 'Contest support request sent — the CICS Student Council will follow up.',
  Access: (name) => `Opening ${name} — this screen isn't built yet.`,
};

function performAction(item: InventoryItem) {
  const buildMessage = ACTION_MESSAGES[item.action];
  const message = buildMessage ? buildMessage(item.name) : `${item.action} — this screen isn’t built yet.`;
  showToast(message, 'success');
}

/**
 * Phase 10 — Inventory Item Detail.
 *
 * Ports INDEX.HTML's `openItemDetail()` (~line 3409): status pill, info
 * text, a key/value detail list (Status/Quantity/Slots/Current queue/Next
 * availability — each row conditional on the field being present, all four
 * independently, unlike Category Detail's list-card "next line" which only
 * shows one of `next`/`queue`), an "unavailable" explanation banner whose
 * copy depends on whether the category is a service (`slots`/`application`)
 * or physical stock (~line 3418-3425), and the action CTA
 * (`invPerformAction()`, preserved verbatim as a prototype toast).
 *
 * Looked up by `{categoryId, itemName}` rather than passed the whole object
 * (route params must be serializable) — `itemName` matches against the
 * category's `items`/`materials`/`slots`, or against `summary.title` for the
 * synthesized "summary-as-item" Category Detail's `SummaryCard` opens
 * (mirrors the source's `Object.assign({name:summary.title,...}, summary)`,
 * ~line 3374/3380).
 */
export function ItemDetailScreen() {
  const { colors, spacing, font, fontSize } = useTheme();
  const navigation = useNavigation<ItemDetailNavigationProp>();
  const { categoryId, itemName } = useRoute<ItemDetailRouteProp>().params;
  const category = inventoryCategories.find((c) => c.id === categoryId);

  const item: InventoryItem | undefined =
    category?.items?.find((i) => i.name === itemName) ??
    category?.materials?.find((i) => i.name === itemName) ??
    category?.slots?.find((i) => i.name === itemName) ??
    (category?.summary && category.summary.title === itemName
      ? {
          name: category.summary.title,
          sub: category.summary.sub,
          status: category.summary.status,
          action: category.summary.action,
          info: category.summary.info,
        }
      : undefined);

  if (!category || !item) return null;

  const rows: { label: string; value: string }[] = [{ label: 'Status', value: item.status.label }];
  if (item.sub) rows.push({ label: 'Quantity / Slots', value: item.sub });
  if (item.queue) rows.push({ label: 'Current queue', value: item.queue });
  if (item.next) rows.push({ label: 'Next availability', value: item.next });

  const isService = category.kind === 'slots' || category.kind === 'application';
  const unavailableNote =
    item.status.type === 'unavailable'
      ? isService
        ? 'No slots available right now. You can check back later or view the next available schedule.'
        : 'Currently unavailable. You can check back later — availability will be updated when items are returned or new stock becomes available.'
      : null;

  return (
    <Screen scroll edges={['top']} contentStyle={{ paddingBottom: 26 }}>
      <View style={[styles.header, { paddingHorizontal: spacing.xxl, paddingTop: spacing.md, paddingBottom: spacing.lg }]}>
        <BackButton onPress={() => navigation.goBack()} accessibilityLabel="Back" />
        <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.xl, color: colors.textPrimary }}>{item.name}</Text>
      </View>

      <View style={{ paddingHorizontal: spacing.xxl, gap: 16 }}>
        <View style={{ alignSelf: 'flex-start' }}>
          <StatusPill {...item.status} />
        </View>

        <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.base, color: colors.textSecondary, lineHeight: fontSize.base * 1.55 }}>
          {item.info}
        </Text>

        <DetailList rows={rows} />

        {unavailableNote ? (
          <View
            style={[
              styles.note,
              { borderRadius: 8, padding: 12, backgroundColor: `${colors.blueLight}1A`, borderColor: `${colors.blueLight}38` },
            ]}
          >
            <Svg width={15} height={15} viewBox="0 0 24 24" fill="none" stroke={colors.blueLight} strokeWidth={2.2}>
              <Circle cx={12} cy={12} r={9} />
              <Line x1={12} y1={11} x2={12} y2={16} />
              <Line x1={12} y1={7.5} x2={12} y2={7.51} />
            </Svg>
            <Text style={{ fontFamily: font.interSemiBold, fontSize: fontSize.base, color: colors.blueLight, lineHeight: fontSize.base * 1.4, flex: 1 }}>
              {unavailableNote}
            </Text>
          </View>
        ) : null}

        <Button label={item.action} onPress={() => performAction(item)} />

        <ProtoNote />
      </View>
    </Screen>
  );
}

const styles = StyleSheet.create({
  header: { flexDirection: 'row', alignItems: 'center', gap: 12 },
  note: { flexDirection: 'row', alignItems: 'flex-start', gap: 8, borderWidth: 1 },
});
