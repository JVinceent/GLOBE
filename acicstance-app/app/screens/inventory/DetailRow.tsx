import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { useTheme } from '../../theme';

interface DetailListProps {
  rows: { label: string; value: string }[];
}

/** Ports `.event-detail-list`/`.event-detail-row` (~line 476) — the
 * key/value rows on Item Detail (Status, Quantity / Slots, Current queue,
 * Next availability). Shared verbatim by the source with Event Detail
 * (Phase 15, not yet migrated) — built locally here rather than promoted to
 * `app/components/`, the same "reuse cross-folder once a later phase
 * actually needs it" approach as `Reveal`. */
export function DetailList({ rows }: DetailListProps) {
  const { colors, radii, spacing, shadows, font, fontSize } = useTheme();

  return (
    <View style={[shadows.card, { backgroundColor: colors.surface, borderRadius: radii.md, paddingHorizontal: spacing.xl }]}>
      {rows.map((row, i) => (
        <View
          key={row.label}
          style={[styles.row, { paddingVertical: 11 }, i < rows.length - 1 && { borderBottomWidth: 1, borderBottomColor: colors.border }]}
        >
          <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.base, color: colors.textSecondary }}>{row.label}</Text>
          <Text style={{ fontFamily: font.interBold, fontSize: fontSize.base, color: colors.textPrimary }}>{row.value}</Text>
        </View>
      ))}
    </View>
  );
}

const styles = StyleSheet.create({
  row: { flexDirection: 'row', justifyContent: 'space-between', gap: 12 },
});
