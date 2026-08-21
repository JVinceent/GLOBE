import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { useTheme } from '../../theme';
import { StarIcon } from './icons';

interface PointsCardProps {
  points: number;
  rewardsAvailable: number;
  onPress: () => void;
}

/** Ports `.points-card` (~line 1070 of INDEX.HTML) — tapping the card OR the
 * Redeem button both just switch to the Rewards tab (source: both wired to
 * `document.getElementById('navRewards').click()`). */
export function PointsCard({ points, rewardsAvailable, onPress }: PointsCardProps) {
  const { spacing, radii, shadows, font, fontSize } = useTheme();

  return (
    <Pressable
      onPress={onPress}
      accessibilityRole="button"
      accessibilityLabel="View Rewards"
      style={{ marginHorizontal: spacing.xxl, marginBottom: spacing.lg }}
    >
      <LinearGradient
        colors={['#0a6dd8', '#1a8fe8']}
        start={{ x: 0, y: 0 }}
        end={{ x: 1, y: 1 }}
        style={[styles.card, shadows.brandGlow, { borderRadius: radii.md, padding: spacing.xl }]}
      >
        <View style={styles.row}>
          <View style={styles.flexShrink}>
            <Text style={{ fontFamily: font.interBold, fontSize: fontSize.sm, color: 'rgba(255,255,255,0.78)', textTransform: 'uppercase', letterSpacing: 1 }}>
              aCICSt Points
            </Text>
            <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.display, color: '#fff', marginTop: 2 }}>
              {points.toLocaleString()} <Text style={{ fontSize: fontSize.lg, fontWeight: '600' }}>pts</Text>
            </Text>
            <View style={styles.previewRow}>
              <StarIcon color="#ffd75e" size={12} />
              <Text style={{ fontFamily: font.interBold, fontSize: fontSize.sm, color: 'rgba(255,255,255,0.82)' }}>
                {rewardsAvailable} reward{rewardsAvailable === 1 ? '' : 's'} available
              </Text>
            </View>
          </View>
          <View style={[styles.redeemBtn, { borderRadius: radii.pill }]}>
            <Text style={{ fontFamily: font.interBold, fontSize: fontSize.sm, color: '#fff' }}>Redeem →</Text>
          </View>
        </View>
      </LinearGradient>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  card: { overflow: 'hidden' },
  row: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', gap: 10 },
  flexShrink: { flexShrink: 1 },
  previewRow: { flexDirection: 'row', alignItems: 'center', gap: 5, marginTop: 7 },
  redeemBtn: { backgroundColor: 'rgba(255,255,255,0.16)', borderWidth: 1, borderColor: 'rgba(255,255,255,0.3)', paddingVertical: 9, paddingHorizontal: 16 },
});
