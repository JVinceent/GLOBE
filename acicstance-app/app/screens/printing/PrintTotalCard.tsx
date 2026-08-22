import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { useTheme } from '../../theme';

interface PrintTotalCardProps {
  total: number;
  points: number;
}

/** Ports `.print-total-card` (~line 1409) — the live-updating price/points
 * summary. `total`/`points` are passed in already computed
 * (`updatePrintTotal()`'s formula lives in the screen, the single source of
 * truth for the calculation itself). */
export function PrintTotalCard({ total, points }: PrintTotalCardProps) {
  const { colors, radii, spacing, shadows, font, fontSize } = useTheme();

  return (
    <LinearGradient
      colors={[colors.blueDeep, colors.blueMid]}
      start={{ x: 0, y: 0 }}
      end={{ x: 1, y: 1 }}
      style={[shadows.brandGlow, { borderRadius: radii.md, paddingVertical: spacing.lg, paddingHorizontal: spacing.xl }]}
    >
      <View style={styles.row}>
        <Text style={{ fontFamily: font.poppinsBold, fontSize: fontSize.base, color: 'rgba(255,255,255,0.85)' }}>Total</Text>
        <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: 22, color: '#fff' }}>₱{total.toFixed(2)}</Text>
      </View>
      <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.sm, color: 'rgba(255,255,255,0.78)', marginTop: 4 }}>
        or <Text style={{ fontFamily: font.interBold, color: '#fff' }}>{points}</Text> aCICSt pts · 10 pts = ₱1
      </Text>
    </LinearGradient>
  );
}

const styles = StyleSheet.create({
  row: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
});
