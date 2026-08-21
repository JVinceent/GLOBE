import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import Svg, { Path } from 'react-native-svg';
import { useTheme } from '../../theme';
import { StatusPill } from '../../components/StatusPill';
import type { InventoryItem } from '../../data/types';

interface ItemCardProps {
  item: InventoryItem;
  onPress: () => void;
}

/** Ports `itemCardHtml()`/`.inv-item-card` (~line 3315) — one row per item,
 * material, or slot inside Category Detail's `items`/`slots` sections. The
 * "next line" below the status/CTA foot row prioritizes `next` over `queue`
 * exactly like the source's ternary (`item.next ? ... : (item.queue ? ... :
 * '')`) — Item Detail (this same phase) shows both independently instead. */
export function ItemCard({ item, onPress }: ItemCardProps) {
  const { colors, radii, spacing, shadows, font, fontSize } = useTheme();
  const nextLine = item.next ? `Next available: ${item.next}` : item.queue || null;

  return (
    <Pressable
      onPress={onPress}
      style={[styles.card, shadows.card, { backgroundColor: colors.surface, borderRadius: radii.md, padding: 15 }]}
    >
      <Text style={{ fontFamily: font.poppinsBold, fontSize: fontSize.md, color: colors.textPrimary, marginBottom: 3 }}>
        {item.name}
      </Text>
      {item.sub ? (
        // CSS margin-collapsing note: the source's `.inv-item-sub{margin-bottom:9px}`
        // and `.inv-item-foot{margin-top:10px}` collapse to a single 10px gap in a
        // normal block flow; RN never collapses margins, so this uses the
        // resolved 10px directly instead of stacking 9+10.
        <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.sm, color: colors.textSecondary, marginBottom: 10 }}>
          {item.sub}
        </Text>
      ) : null}
      <View style={[styles.foot, !item.sub && { marginTop: 10 }]}>
        <StatusPill {...item.status} />
        <View style={styles.cta}>
          <Text style={{ fontFamily: font.interBold, fontSize: fontSize.base, color: colors.blueLight }}>{item.action}</Text>
          <Svg width={11} height={11} viewBox="0 0 24 24" fill="none" stroke={colors.blueLight} strokeWidth={3}>
            <Path d="M5 12h14M13 6l6 6-6 6" strokeLinecap="round" strokeLinejoin="round" />
          </Svg>
        </View>
      </View>
      {nextLine ? (
        <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.sm, color: colors.textTertiary, marginTop: spacing.sm }}>
          {nextLine}
        </Text>
      ) : null}
    </Pressable>
  );
}

const styles = StyleSheet.create({
  card: {},
  foot: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', gap: 10 },
  cta: { flexDirection: 'row', alignItems: 'center', gap: 3, flexShrink: 0 },
});
