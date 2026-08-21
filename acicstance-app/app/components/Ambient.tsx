import React, { useEffect } from 'react';
import { StyleSheet, View } from 'react-native';
import Svg, { Defs, RadialGradient, Stop, Circle } from 'react-native-svg';
import Animated, {
  Easing,
  useAnimatedStyle,
  useReducedMotion,
  useSharedValue,
  withRepeat,
  withSequence,
  withTiming,
} from 'react-native-reanimated';
import { useTheme } from '../theme';

/**
 * Ports `.ambient` — three soft, slowly-drifting glows behind the
 * Auth/Onboarding entry experience (INDEX.HTML ~line 140: "reserved for the
 * Auth/Onboarding entry experience only, fades out on Home"). Purely
 * decorative — `pointerEvents="none"` so it never intercepts touches.
 *
 * The source draws these as solid circles + `filter:blur(60px)`. RN's CSS
 * Filter Effects `filter` style prop is not applied by the installed
 * react-native-web (verified empirically — renders `filter:none`), so this
 * uses an SVG radial gradient (opaque center fading to transparent edge)
 * instead, which reproduces the same soft-glow look reliably on every
 * platform rather than depending on inconsistent `filter` support.
 *
 * Under reduced motion the source keeps the glow but stops the drift
 * (`.ambient span{animation:none}`); this does the same rather than hiding it.
 */
export function Ambient() {
  const { colors } = useTheme();
  const reducedMotion = useReducedMotion();

  return (
    <View style={[StyleSheet.absoluteFill, styles.wrap]} pointerEvents="none">
      <Blob size={260} top={-90} left={-70} color={colors.blueMid} duration={16000} reverse={false} reducedMotion={reducedMotion} />
      <Blob size={220} bottom={60} right={-80} color={colors.cyan} duration={20000} reverse={true} reducedMotion={reducedMotion} />
      <Blob size={180} bottom={-100} left={40} color={colors.blueDeep} duration={24000} reverse={true} reducedMotion={reducedMotion} />
    </View>
  );
}

interface BlobProps {
  size: number;
  color: string;
  duration: number;
  reverse: boolean;
  reducedMotion: boolean;
  top?: number;
  left?: number;
  right?: number;
  bottom?: number;
}

function Blob({ size, color, duration, reverse, reducedMotion, top, left, right, bottom }: BlobProps) {
  const progress = useSharedValue(0);
  const gradientId = React.useId();

  useEffect(() => {
    if (reducedMotion) return;
    const half = duration / 2;
    // Ports `@keyframes drift1/drift2`: ease-in-out out to the peak, back to
    // rest, looping — `reverse` only flips which direction the drift is at
    // t=0 (drift1 reversed = same shape as drift2's opposite-sign offsets).
    progress.value = withRepeat(
      withSequence(
        withTiming(1, { duration: half, easing: Easing.inOut(Easing.quad) }),
        withTiming(0, { duration: half, easing: Easing.inOut(Easing.quad) })
      ),
      -1,
      false
    );
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [reducedMotion]);

  const dx = reverse ? -25 : 30;
  const dy = reverse ? -15 : 20;
  const peakScale = reverse ? 1.05 : 1.08;

  const animatedStyle = useAnimatedStyle(() => ({
    transform: [
      { translateX: progress.value * dx },
      { translateY: progress.value * dy },
      { scale: 1 + progress.value * (peakScale - 1) },
    ],
  }));

  return (
    <Animated.View style={[{ position: 'absolute', width: size, height: size, top, left, right, bottom }, animatedStyle]}>
      <Svg width={size} height={size} viewBox={`0 0 ${size} ${size}`}>
        <Defs>
          <RadialGradient id={gradientId} cx="50%" cy="50%" r="50%">
            <Stop offset="0%" stopColor={color} stopOpacity={0.42} />
            <Stop offset="60%" stopColor={color} stopOpacity={0.22} />
            <Stop offset="100%" stopColor={color} stopOpacity={0} />
          </RadialGradient>
        </Defs>
        <Circle cx={size / 2} cy={size / 2} r={size / 2} fill={`url(#${gradientId})`} />
      </Svg>
    </Animated.View>
  );
}

const styles = StyleSheet.create({
  wrap: { overflow: 'hidden', zIndex: 0 },
});
