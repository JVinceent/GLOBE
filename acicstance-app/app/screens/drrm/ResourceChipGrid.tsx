import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { useTheme } from '../../theme';
import { drrmIcon } from './icons';
import type { DrrmResourceItem } from '../../data/types';

interface ResourceChipGridProps {
  items: DrrmResourceItem[];
}

/** Ports `#drrmResourceGrid`/`.drrm-resource-chip` (~line 1543, 2936-2938) —
 * a fixed 2-column CSS Grid in the source; chunked into row-pairs the same
 * way `printing/TileGrid.tsx` (Phase 11) and Rewards' `RedeemCard` (Phase 6)
 * handle their own 2-up grids, since RN has no CSS Grid. Deliberately not
 * interactive — the source never attaches a click handler to these chips;
 * no quantities, no cart. */
export function ResourceChipGrid({ items }: ResourceChipGridProps) {
  const { spacing } = useTheme();

  return (
    <View>
      {chunkPairs(items).map((pair, i) => {
        const [first, second] = pair;
        return (
          <View key={first.name} style={[styles.row, i > 0 && { marginTop: spacing.sm }]}>
            <View style={[styles.chipWrap, { marginRight: spacing.sm }]}>
              <ResourceChip item={first} />
            </View>
            <View style={styles.chipWrap}>{second ? <ResourceChip item={second} /> : null}</View>
          </View>
        );
      })}
    </View>
  );
}

function ResourceChip({ item }: { item: DrrmResourceItem }) {
  const { colors, radii, shadows, font, fontSize } = useTheme();
  return (
    <View style={[styles.chip, shadows.card, { backgroundColor: colors.surface, borderRadius: radii.sm, paddingVertical: 10, paddingHorizontal: 11 }]}>
      {drrmIcon(item.icon, colors.blueLight, 18)}
      <Text style={{ fontFamily: font.interSemiBold, fontSize: fontSize.sm, color: colors.textPrimary, lineHeight: fontSize.sm * 1.25, flex: 1 }}>
        {item.name}
      </Text>
    </View>
  );
}

function chunkPairs<T>(items: T[]): [T, T | undefined][] {
  const pairs: [T, T | undefined][] = [];
  for (let i = 0; i < items.length; i += 2) {
    pairs.push([items[i], items[i + 1]]);
  }
  return pairs;
}

const styles = StyleSheet.create({
  row: { flexDirection: 'row' },
  chipWrap: { flex: 1 },
  chip: { flexDirection: 'row', alignItems: 'center', gap: 8 },
});
