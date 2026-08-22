import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { useTheme } from '../../theme';
import { drrmIcon } from './icons';
import type { QuickActionItem } from '../../data/types';

interface QuickActionGridProps {
  items: QuickActionItem[];
  onPress: (item: QuickActionItem) => void;
}

/**
 * Ports `#drrmQuickActions`/`.qa-card` (~line 1540, 2913-2921) — visually
 * the same 3-column tile shape as Home's `.qa-card` Quick Access grid
 * (Phase 4's `QuickAccess.tsx`), but that component is hardcoded to Home's
 * own fixed 3 items/handlers, so this is a fresh, generic sibling rather
 * than a forced reuse — same precedent as Phase 11's `TileGrid` staying
 * local instead of retrofitting Rewards' tile grid. Every tap here is an
 * explicit prototype stub (`onPress` always shows a "not built yet" toast,
 * ~line 2920) — Migration.md: do not invent destination screens for these.
 */
export function QuickActionGrid({ items, onPress }: QuickActionGridProps) {
  const { colors, radii, spacing, shadows, font, fontSize } = useTheme();

  return (
    <View style={styles.grid}>
      {items.map((item) => (
        <Pressable
          key={item.label}
          onPress={() => onPress(item)}
          style={[styles.card, shadows.card, { backgroundColor: colors.surface, borderRadius: radii.md, paddingVertical: spacing.lg }]}
        >
          {drrmIcon(item.icon, colors.blueLight, 22)}
          <Text
            style={{
              fontFamily: font.poppinsBold,
              fontSize: fontSize.sm,
              color: colors.textPrimary,
              textAlign: 'center',
              lineHeight: fontSize.sm * 1.25,
              marginTop: 9,
            }}
          >
            {item.label}
          </Text>
        </Pressable>
      ))}
    </View>
  );
}

const styles = StyleSheet.create({
  grid: { flexDirection: 'row', gap: 10 },
  card: { flex: 1, alignItems: 'center', justifyContent: 'center', paddingHorizontal: 6 },
});
