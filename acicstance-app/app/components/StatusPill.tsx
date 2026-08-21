import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { useTheme } from '../theme';
import type { StatusPillData } from '../data/types';

/** Ports `.inv-status` — the shared dot+label availability pill reused by Inventory
 * category rows, item cards, and (as `.tx-status`, a borderless variant) Transaction
 * History rows. */
export function StatusPill({ label, type }: StatusPillData) {
  const { statusColors, font, fontSize, letterSpacing } = useTheme();
  const { fg, bg } = statusColors[type];

  return (
    <View style={[styles.pill, { backgroundColor: bg }]}>
      <View style={[styles.dot, { backgroundColor: fg }]} />
      <Text style={{ color: fg, fontFamily: font.interBold, fontSize: fontSize.sm, letterSpacing: letterSpacing.tight, textTransform: 'uppercase' }}>
        {label}
      </Text>
    </View>
  );
}

const styles = StyleSheet.create({
  pill: { flexDirection: 'row', alignItems: 'center', gap: 5, paddingVertical: 3, paddingHorizontal: 9, borderRadius: 999, alignSelf: 'flex-start' },
  dot: { width: 6, height: 6, borderRadius: 3 },
});
