import React, { useEffect } from 'react';
import { Image, StyleSheet } from 'react-native';
import { useNavigation } from '@react-navigation/native';
import type { NativeStackNavigationProp } from '@react-navigation/native-stack';
import { LinearGradient } from 'expo-linear-gradient';
import Animated, {
  Easing,
  runOnJS,
  useAnimatedStyle,
  useReducedMotion,
  useSharedValue,
  withDelay,
  withTiming,
} from 'react-native-reanimated';
import { useTheme } from '../theme';
import type { RootStackParamList } from '../navigation/types';

const LOGO_WHITE = require('../assets/brand/logo-mark-white.png');
const HOLD_MS = 3000; // matches the source's `setTimeout(dismiss, 3000)`
const EXIT_MS = 450; // matches the source's `gsap.to(splash, {..., duration:.45})`

/**
 * Phase 1 — App Bootstrap & Splash.
 *
 * Ports INDEX.HTML's `.splash-screen`/`.splash-icon-tile` (~line 118): a
 * branded blue-gradient icon tile holding the white logo mark, shown for a
 * fixed 3s before the app hands off to Auth. The source technique is a CSS
 * overlay (`position:absolute; inset:0; z-index:60`) that fades out to reveal
 * the Auth view sitting underneath it in the same DOM; the RN equivalent is
 * this screen replacing itself with Auth via `navigation.replace` once its
 * hold+exit timing finishes, which is user-visibly identical.
 *
 * Motion matches the source's GSAP timeline exactly:
 *   - tile: opacity 0->1, scale .85->1, 500ms, ease-out (`power2.out`)
 *   - whole screen: fades out over 450ms starting at the 3000ms mark
 *     (`delay:3, duration:.45, ease:'power2.in'`), then the screen is
 *     dismissed on completion.
 * `useReducedMotion()` mirrors the source's own `prefers-reduced-motion`
 * fast path: skip both tweens, still hold for the same 3000ms, then hand off
 * with no fade (INDEX.HTML's reduced-motion branch does exactly this).
 */
export function SplashScreen() {
  const { colors, shadows } = useTheme();
  const navigation = useNavigation<NativeStackNavigationProp<RootStackParamList, 'Splash'>>();
  const reducedMotion = useReducedMotion();

  const tileOpacity = useSharedValue(reducedMotion ? 1 : 0);
  const tileScale = useSharedValue(reducedMotion ? 1 : 0.85);
  const screenOpacity = useSharedValue(1);

  const tileStyle = useAnimatedStyle(() => ({
    opacity: tileOpacity.value,
    transform: [{ scale: tileScale.value }],
  }));
  const screenStyle = useAnimatedStyle(() => ({ opacity: screenOpacity.value }));

  useEffect(() => {
    const goToAuth = () => navigation.replace('Auth');

    if (reducedMotion) {
      const timer = setTimeout(goToAuth, HOLD_MS);
      return () => clearTimeout(timer);
    }

    tileOpacity.value = withTiming(1, { duration: 500, easing: Easing.out(Easing.cubic) });
    tileScale.value = withTiming(1, { duration: 500, easing: Easing.out(Easing.cubic) });
    screenOpacity.value = withDelay(
      HOLD_MS,
      withTiming(0, { duration: EXIT_MS, easing: Easing.in(Easing.quad) }, (finished) => {
        if (finished) runOnJS(goToAuth)();
      })
    );
    // navigation is stable from useNavigation(); intentionally not re-running this timeline on re-render.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [reducedMotion]);

  return (
    <Animated.View style={[styles.screen, { backgroundColor: colors.bg }, screenStyle]}>
      <Animated.View style={tileStyle}>
        <LinearGradient colors={[colors.blueMid, colors.blueDeep]} style={[styles.tile, shadows.brandGlow]}>
          <Image source={LOGO_WHITE} style={styles.logo} resizeMode="contain" />
        </LinearGradient>
      </Animated.View>
    </Animated.View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, alignItems: 'center', justifyContent: 'center' },
  tile: {
    width: 128,
    height: 128,
    borderRadius: 28,
    alignItems: 'center',
    justifyContent: 'center',
  },
  logo: { width: 72, height: 72 },
});
