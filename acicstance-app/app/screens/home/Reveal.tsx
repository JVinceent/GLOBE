import React, { useEffect } from 'react';
import { ViewStyle } from 'react-native';
import Animated, {
  Easing,
  useAnimatedStyle,
  useReducedMotion,
  useSharedValue,
  withDelay,
  withTiming,
} from 'react-native-reanimated';

interface RevealProps {
  children: React.ReactNode;
  /** ms before this element's own tween starts — approximates the source's
   * GSAP timeline stagger/position offsets (`enterHome()`, ~line 3586). */
  delay?: number;
  /** px the element travels FROM, settling to 0 — positive = from below/right. */
  fromY?: number;
  fromX?: number;
  style?: ViewStyle;
}

/**
 * A mount-triggered fade + slide, used to approximate `enterHome()`'s
 * staggered GSAP entrance timeline (top-strip slides down, points card and
 * quick-access/service/event cards slide up/in with a stagger, in that
 * order) without hand-copying its exact position-parameter math — the
 * source's own comment frames it as "a small sparkle as the rewards preview
 * settles in," i.e. polish, not a load-bearing spec. Skipped entirely under
 * reduced motion (source: `else { ambient.style.display='none' }`, no tween).
 */
export function Reveal({ children, delay = 0, fromY = 0, fromX = 0, style }: RevealProps) {
  const reducedMotion = useReducedMotion();
  const opacity = useSharedValue(reducedMotion ? 1 : 0);
  const translateY = useSharedValue(reducedMotion ? 0 : fromY);
  const translateX = useSharedValue(reducedMotion ? 0 : fromX);

  useEffect(() => {
    if (reducedMotion) return;
    const config = { duration: 420, easing: Easing.out(Easing.cubic) };
    opacity.value = withDelay(delay, withTiming(1, config));
    translateY.value = withDelay(delay, withTiming(0, config));
    translateX.value = withDelay(delay, withTiming(0, config));
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const animatedStyle = useAnimatedStyle(() => ({
    opacity: opacity.value,
    transform: [{ translateY: translateY.value }, { translateX: translateX.value }],
  }));

  return <Animated.View style={[style, animatedStyle]}>{children}</Animated.View>;
}
