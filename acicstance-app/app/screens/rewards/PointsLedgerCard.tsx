import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { useTheme } from '../../theme';
import type { PointsHistoryEntry } from '../../data/types';

interface PointsLedgerCardProps {
  entries: PointsHistoryEntry[];
}

/** Ports `#ledgerCard` ("Points ledger", ~line 1192) — `pointsHistory`
 * rendered as a flat list, most-recent first (fixture order is already the
 * source's `history` array order — do not re-sort). Note the negative-delta
 * color is `--text-secondary` in the source (~line 608), NOT an error/red
 * tone — kept exactly, not remapped to `colors.error`. */
export function PointsLedgerCard({ entries }: PointsLedgerCardProps) {
  const { colors, radii, spacing, shadows, font, fontSize } = useTheme();

  return (
    <View
      style={{
        marginHorizontal: spacing.xxl,
        marginBottom: spacing.lg,
        backgroundColor: colors.surface,
        borderRadius: radii.md,
        padding: spacing.xl,
        ...shadows.card,
      }}
    >
      <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.md + 2, color: colors.textPrimary, marginBottom: 14 }}>
        Points ledger
      </Text>
      <View>
        {entries.map((entry, i) => (
          <View
            key={entry.id}
            style={[
              styles.row,
              { paddingVertical: spacing.md },
              i < entries.length - 1 && { borderBottomWidth: 1, borderBottomColor: colors.border },
            ]}
          >
            <View style={styles.mid}>
              <Text style={{ fontFamily: font.interBold, fontSize: fontSize.base, color: colors.textPrimary }}>
                {entry.name}
              </Text>
              <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.sm, color: colors.textTertiary, marginTop: 2 }}>
                {entry.sub}
              </Text>
            </View>
            <Text
              style={{
                fontFamily: font.interBold,
                fontSize: fontSize.base,
                color: entry.positive ? colors.success : colors.textSecondary,
              }}
            >
              {entry.delta} pts
            </Text>
          </View>
        ))}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  row: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', gap: 12 },
  mid: { flex: 1, minWidth: 0 },
});
