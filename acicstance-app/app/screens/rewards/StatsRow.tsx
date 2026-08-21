import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { useTheme } from '../../theme';

interface StatsRowProps {
  lifetime: number;
  redeemed: number;
  completed: number;
}

/** Ports `.rw-stats` (~line 1172) — the 3-up Lifetime/Redeemed/Completed
 * summary row (`rewardsStats` fixture). */
export function StatsRow({ lifetime, redeemed, completed }: StatsRowProps) {
  const { colors, radii, spacing, shadows, font, fontSize } = useTheme();

  const stats = [
    { label: 'Lifetime', value: lifetime },
    { label: 'Redeemed', value: redeemed },
    { label: 'Completed', value: completed },
  ];

  return (
    <View style={[styles.row, { marginHorizontal: spacing.xxl, marginBottom: spacing.lg, gap: spacing.md }]}>
      {stats.map((s) => (
        <View
          key={s.label}
          style={[
            styles.stat,
            shadows.card,
            { backgroundColor: colors.surface, borderRadius: radii.sm, paddingVertical: spacing.md, paddingHorizontal: spacing.sm },
          ]}
        >
          <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.lg + 1, color: colors.textPrimary }}>
            {s.value.toLocaleString()}
          </Text>
          <Text
            style={{
              fontFamily: font.interSemiBold,
              fontSize: fontSize.xs,
              color: colors.textTertiary,
              textTransform: 'uppercase',
              letterSpacing: 0.6,
              marginTop: 3,
            }}
          >
            {s.label}
          </Text>
        </View>
      ))}
    </View>
  );
}

const styles = StyleSheet.create({
  row: { flexDirection: 'row' },
  stat: { flex: 1, alignItems: 'center' },
});
