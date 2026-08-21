import React, { useEffect } from 'react';
import { StyleSheet, Text } from 'react-native';
import { BlurView } from 'expo-blur';
import Svg, { Path } from 'react-native-svg';
import Animated, { Easing, useAnimatedStyle, useSharedValue, withDelay, withTiming } from 'react-native-reanimated';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { useTheme } from '../theme';
import { useToastStore } from '../state/toastStore';

/**
 * Ports `.toast`/`.toast-pill` — a centered, frosted-material system pill anchored
 * near the top of the screen (not an edge-to-edge snackbar). Mount ONCE near the
 * navigation root; every screen triggers it via `showToast()` (state/toastStore),
 * mirroring the source's single shared `showToast()` function.
 *
 * Timing matches the source's GSAP tween: quick overshoot-in (~320ms), a 1.5s hold,
 * then a faster fade-out (~220ms) — "exit faster than enter".
 */
export function Toast() {
  const { colors, font, fontSize } = useTheme();
  const insets = useSafeAreaInsets();
  const { message, type, token } = useToastStore();
  const opacity = useSharedValue(0);
  const scale = useSharedValue(0.9);

  useEffect(() => {
    if (!message) return;
    opacity.value = withTiming(1, { duration: 320, easing: Easing.out(Easing.back(1.4)) });
    scale.value = withTiming(1, { duration: 320, easing: Easing.out(Easing.back(1.4)) });
    opacity.value = withDelay(1500, withTiming(0, { duration: 220, easing: Easing.in(Easing.ease) }));
    scale.value = withDelay(1500, withTiming(0.95, { duration: 220, easing: Easing.in(Easing.ease) }));
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [token]);

  const animatedStyle = useAnimatedStyle(() => ({
    opacity: opacity.value,
    transform: [{ scale: scale.value }],
  }));

  if (!message) return null;

  const iconColor = type === 'error' ? colors.error : type === 'success' ? colors.success : colors.textPrimary;

  return (
    <Animated.View pointerEvents="none" style={[styles.wrap, { top: insets.top + 52 }, animatedStyle]}>
      <BlurView intensity={40} tint={colors.mode === 'dark' ? 'dark' : 'light'} style={[styles.pill, { borderColor: colors.materialBorder }]}>
        <Svg width={15} height={15} viewBox="0 0 24 24" fill="none" stroke={iconColor} strokeWidth={2.5}>
          <Path d="M20 6L9 17l-5-5" strokeLinecap="round" strokeLinejoin="round" />
        </Svg>
        <Text style={{ fontFamily: font.interSemiBold, fontSize: fontSize.base, color: colors.textPrimary, flexShrink: 1 }}>
          {message}
        </Text>
      </BlurView>
    </Animated.View>
  );
}

const styles = StyleSheet.create({
  wrap: { position: 'absolute', left: 0, right: 0, alignItems: 'center', zIndex: 20 },
  pill: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
    maxWidth: '85%',
    paddingVertical: 10,
    paddingHorizontal: 16,
    borderRadius: 999,
    borderWidth: 1,
    overflow: 'hidden',
  },
});
