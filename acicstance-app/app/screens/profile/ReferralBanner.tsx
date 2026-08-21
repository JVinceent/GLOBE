import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import Animated, { useAnimatedStyle, useSharedValue, withTiming } from 'react-native-reanimated';
import { useTheme } from '../../theme';
import { GiftIcon } from '../rewards/icons';
import { ChevronRightIcon } from '../home/icons';

interface ReferralBannerProps {
  onPress: () => void;
}

/** Ports `#profileReferral` (`.profile-promo`, ~line 1206) — "Refer a
 * classmate / Earn 50 pts when they sign up." Same gift glyph as Rewards'
 * redeem CTA (`GiftIcon`), reused here with `--blue-light` instead of white
 * (~line 3093-3094: the tap itself just shows a success toast, no real
 * referral-link/clipboard integration in the source). */
export function ReferralBanner({ onPress }: ReferralBannerProps) {
  const { colors, radii, spacing, shadows, font, fontSize } = useTheme();
  const scale = useSharedValue(1);
  const animatedStyle = useAnimatedStyle(() => ({ transform: [{ scale: scale.value }] }));

  return (
    <Pressable
      onPress={onPress}
      onPressIn={() => (scale.value = withTiming(0.98, { duration: 100 }))}
      onPressOut={() => (scale.value = withTiming(1, { duration: 120 }))}
      style={{ marginHorizontal: spacing.xxl, marginBottom: spacing.md }}
    >
      <Animated.View style={animatedStyle}>
        <LinearGradient
          colors={[colors.surface2, colors.surface]}
          start={{ x: 0, y: 0 }}
          end={{ x: 1, y: 1 }}
          style={[styles.card, shadows.card, { borderRadius: radii.md, padding: spacing.lg }]}
        >
          <View style={[styles.icon, { backgroundColor: colors.surface3 }]}>
            <GiftIcon size={20} color={colors.blueLight} />
          </View>
          <View style={styles.textCol}>
            <Text style={{ fontFamily: font.interBold, fontSize: fontSize.md, color: colors.textPrimary }}>
              Refer a classmate
            </Text>
            <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.sm, color: colors.textSecondary }}>
              Earn 50 pts when they sign up
            </Text>
          </View>
          <ChevronRightIcon color={colors.textTertiary} size={16} />
        </LinearGradient>
      </Animated.View>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  card: { flexDirection: 'row', alignItems: 'center', gap: 12 },
  icon: { width: 38, height: 38, borderRadius: 12, alignItems: 'center', justifyContent: 'center' },
  textCol: { flex: 1, minWidth: 0 },
});
