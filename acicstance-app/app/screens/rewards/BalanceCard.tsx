import React from 'react';
import { Pressable, StyleSheet, Text } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { useTheme } from '../../theme';

interface BalanceCardProps {
  points: number;
  onRedeemPress: () => void;
}

/** Ports `.rw-balance` (~line 1165) — the "Current Balance" hero card. Same
 * brand-gradient/glow treatment as Home's `PointsCard` (Phase 4), reused here
 * rather than reinvented. `onRedeemPress` scrolls to the Redeem Points card,
 * mirroring `#redeemPointsQuickBtn`'s `scrollIntoView` (~line 3092). */
export function BalanceCard({ points, onRedeemPress }: BalanceCardProps) {
  const { colors, spacing, radii, shadows, font, fontSize } = useTheme();

  return (
    <LinearGradient
      colors={[colors.blueDeep, colors.blueMid]}
      start={{ x: 0, y: 0 }}
      end={{ x: 1, y: 1 }}
      style={[
        styles.card,
        shadows.brandGlow,
        { marginHorizontal: spacing.xxl, marginBottom: spacing.lg, borderRadius: radii.lg, padding: spacing.xl },
      ]}
    >
      <Text
        style={{
          fontFamily: font.interBold,
          fontSize: fontSize.sm,
          color: 'rgba(255,255,255,0.72)',
          textTransform: 'uppercase',
          letterSpacing: 1,
          marginBottom: 8,
        }}
      >
        Current Balance
      </Text>
      <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.displayLg, color: '#fff' }}>
        {points.toLocaleString()} <Text style={{ fontSize: fontSize.lg, fontWeight: '600' }}>pts</Text>
      </Text>
      <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.base, color: 'rgba(255,255,255,0.78)', marginTop: 4 }}>
        10 pts = ₱1 · 10:1 conversion to Globe Rewards
      </Text>
      <Pressable onPress={onRedeemPress} style={[styles.button, { borderRadius: radii.pill, marginTop: 16 }]}>
        <Text style={{ fontFamily: font.interBold, fontSize: fontSize.base, color: '#fff' }}>Redeem points</Text>
      </Pressable>
    </LinearGradient>
  );
}

const styles = StyleSheet.create({
  card: { overflow: 'hidden' },
  button: { width: '100%', paddingVertical: 13, alignItems: 'center', backgroundColor: 'rgba(255,255,255,0.16)' },
});
