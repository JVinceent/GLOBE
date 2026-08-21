import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { useTheme } from '../../theme';
import type { EarnRule } from '../../data/types';

interface EarnCardProps {
  rules: EarnRule[];
}

/** Ports the "How to Earn" `.rw-card` (~line 1187) — a static list of
 * `earnRules`, no interaction (unlike the redeem tiles, these rows aren't
 * buttons in the source). */
export function EarnCard({ rules }: EarnCardProps) {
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
        How to Earn
      </Text>
      <View style={{ gap: spacing.lg }}>
        {rules.map((rule) => (
          <View key={rule.id} style={styles.row}>
            <View style={styles.left}>
              <View style={[styles.dot, { backgroundColor: colors.blueLight }]} />
              <Text style={{ fontFamily: font.interMedium, fontSize: fontSize.base, color: colors.textSecondary }}>
                {rule.name}
              </Text>
            </View>
            <Text style={{ fontFamily: font.interBold, fontSize: fontSize.sm, color: colors.success }}>{rule.pts}</Text>
          </View>
        ))}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  row: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', gap: 10 },
  left: { flexDirection: 'row', alignItems: 'center', gap: 10, flexShrink: 1 },
  dot: { width: 6, height: 6, borderRadius: 3, flexShrink: 0 },
});
