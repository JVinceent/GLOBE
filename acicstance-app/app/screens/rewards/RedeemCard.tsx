import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import Animated, { useAnimatedStyle, useSharedValue, withTiming } from 'react-native-reanimated';
import { useTheme } from '../../theme';
import { showToast } from '../../state/toastStore';
import { GiftIcon } from './icons';
import type { Reward } from '../../data/types';

interface RedeemCardProps {
  options: Reward[];
}

/** Ports `#redeemCard` (~line 1178) — the "Redeem Points" preview card: a
 * 2-up grid of `redeemOptions` tiles plus a "View More →" CTA. Tapping any
 * tile, or the CTA, is an explicit prototype stub in the source (~line 3088,
 * 3091) — do NOT wire these to a real redemption/transaction flow
 * (Migration.md Phase 6's critical distinction). */
export function RedeemCard({ options }: RedeemCardProps) {
  const { colors, radii, spacing, shadows, font, fontSize } = useTheme();
  const scale = useSharedValue(1);
  const animatedStyle = useAnimatedStyle(() => ({ transform: [{ scale: scale.value }] }));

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
      <View style={styles.head}>
        <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.md + 2, color: colors.textPrimary }}>
          Redeem Points
        </Text>
        <Text style={{ fontFamily: font.interSemiBold, fontSize: fontSize.sm, color: colors.textTertiary }}>
          10 pts = ₱1
        </Text>
      </View>

      <View style={{ marginBottom: spacing.lg }}>
        {chunkPairs(options).map((pair, i) => (
          <View key={pair[0].id} style={[styles.gridRow, i > 0 && { marginTop: spacing.md }]}>
            <View style={styles.tileWrap}>
              <RewardTile reward={pair[0]} />
            </View>
            {pair[1] ? (
              <View style={[styles.tileWrap, { marginLeft: spacing.md }]}>
                <RewardTile reward={pair[1]} />
              </View>
            ) : (
              <View style={[styles.tileWrap, { marginLeft: spacing.md }]} />
            )}
          </View>
        ))}
      </View>

      <Pressable
        onPress={() => showToast('Redeem Points — this screen isn’t built yet.')}
        onPressIn={() => (scale.value = withTiming(0.97, { duration: 100 }))}
        onPressOut={() => (scale.value = withTiming(1, { duration: 120 }))}
      >
        <Animated.View
          style={[
            animatedStyle,
            styles.moreBtn,
            shadows.brandGlow,
            { backgroundColor: colors.blueMid, borderRadius: radii.pill, paddingVertical: spacing.lg },
          ]}
        >
          <GiftIcon size={16} />
          <Text style={{ fontFamily: font.interBold, fontSize: fontSize.lg, color: '#fff', marginLeft: 8 }}>
            View More →
          </Text>
        </Animated.View>
      </Pressable>
    </View>
  );
}

function RewardTile({ reward }: { reward: Reward }) {
  const { colors, radii, spacing, font, fontSize } = useTheme();
  const scale = useSharedValue(1);
  const animatedStyle = useAnimatedStyle(() => ({ transform: [{ scale: scale.value }] }));

  return (
    <Pressable
      onPress={() => showToast(`Redeem ${reward.name} — this screen isn’t built yet.`)}
      onPressIn={() => (scale.value = withTiming(0.97, { duration: 100 }))}
      onPressOut={() => (scale.value = withTiming(1, { duration: 120 }))}
    >
      <Animated.View
        style={[animatedStyle, { backgroundColor: colors.surface2, borderRadius: radii.sm, padding: spacing.lg }]}
      >
        <Text style={{ fontFamily: font.interBold, fontSize: fontSize.base, color: colors.textPrimary, marginBottom: 4 }}>
          {reward.name}
        </Text>
        <Text style={{ fontFamily: font.interSemiBold, fontSize: fontSize.sm, color: colors.blueLight }}>
          {reward.costPts} pts
        </Text>
      </Animated.View>
    </Pressable>
  );
}

/** `redeemOptions` renders as a fixed 2-column grid (`.redeem-grid`, CSS Grid
 * with `grid-template-columns:1fr 1fr`) — chunked into row-pairs here since RN
 * has no CSS Grid; a leftover odd tile gets a same-width invisible spacer so
 * it doesn't stretch to fill the row. */
function chunkPairs<T>(items: T[]): [T, T | undefined][] {
  const pairs: [T, T | undefined][] = [];
  for (let i = 0; i < items.length; i += 2) {
    pairs.push([items[i], items[i + 1]]);
  }
  return pairs;
}

const styles = StyleSheet.create({
  head: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'baseline', marginBottom: 14 },
  gridRow: { flexDirection: 'row' },
  tileWrap: { flex: 1 },
  moreBtn: { flexDirection: 'row', alignItems: 'center', justifyContent: 'center' },
});
