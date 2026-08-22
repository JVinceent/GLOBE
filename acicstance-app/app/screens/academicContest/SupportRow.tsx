import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { useTheme } from '../../theme';
import { supportIcon } from './icons';
import type { SupportItem } from '../../data/types';

interface SupportRowProps {
  item: SupportItem;
  isLast?: boolean;
}

/** Ports `.support-row` (~line 844) — a plain, non-interactive icon + name +
 * description row. Deliberately has no status pill, stepper, or CTA of its
 * own (Migration.md: "no quantity, no cart, no tracking") — the list is
 * purely informational, with the one available action (Request Assistance)
 * living below it as a single screen-level button instead. */
export function SupportRow({ item, isLast }: SupportRowProps) {
  const { colors, font, fontSize } = useTheme();

  return (
    <View style={[styles.row, { paddingVertical: 14, paddingHorizontal: 16 }, !isLast && { borderBottomWidth: 1, borderBottomColor: colors.border }]}>
      <View style={styles.icon}>{supportIcon(item.icon, colors.blueLight, 22)}</View>
      <View style={styles.text}>
        <Text style={{ fontFamily: font.interBold, fontSize: fontSize.md, color: colors.textPrimary }}>{item.name}</Text>
        <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.sm, color: colors.textSecondary, lineHeight: fontSize.sm * 1.4, marginTop: 3 }}>
          {item.desc}
        </Text>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  row: { flexDirection: 'row', alignItems: 'flex-start', gap: 12 },
  icon: { width: 22, height: 22, alignItems: 'center', justifyContent: 'center', flexShrink: 0, marginTop: 1 },
  text: { flex: 1, minWidth: 0 },
});
