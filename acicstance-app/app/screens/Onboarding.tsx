import React, { useEffect, useState } from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { useNavigation } from '@react-navigation/native';
import type { NativeStackNavigationProp } from '@react-navigation/native-stack';
import { SafeAreaView } from 'react-native-safe-area-context';
import { LinearGradient } from 'expo-linear-gradient';
import Svg, { Circle, Path, Rect } from 'react-native-svg';
import Animated, { Easing, useAnimatedStyle, useReducedMotion, useSharedValue, withTiming } from 'react-native-reanimated';
import { useTheme } from '../theme';
import { Ambient } from '../components/Ambient';
import { Button } from '../components/Button';
import { onboardingSlides } from '../data/fixtures/onboarding';
import type { RootStackParamList } from '../navigation/types';

/** Ports the three `.ob-slide` icons (~line 1037/1044/1051 of INDEX.HTML) —
 * always white, since they sit on a colored gradient tile regardless of theme. */
const SLIDE_ICONS: Record<string, React.ReactNode> = {
  queue: (
    <Svg width={44} height={44} viewBox="0 0 24 24" fill="none" stroke="white" strokeWidth={2}>
      <Circle cx={12} cy={12} r={9} />
      <Path d="M12 7v5l3.5 2" strokeLinecap="round" strokeLinejoin="round" />
    </Svg>
  ),
  services: (
    <Svg width={44} height={44} viewBox="0 0 24 24" fill="none" stroke="white" strokeWidth={2}>
      <Rect x={3} y={3} width={7} height={7} rx={1.5} />
      <Rect x={14} y={3} width={7} height={7} rx={1.5} />
      <Rect x={3} y={14} width={7} height={7} rx={1.5} />
      <Rect x={14} y={14} width={7} height={7} rx={1.5} />
    </Svg>
  ),
  points: (
    <Svg width={44} height={44} viewBox="0 0 24 24" fill="none" stroke="white" strokeWidth={2}>
      <Path d="M12 8c-2 0-3.5-1-3.5-2.5S9.5 3 11 3.5 12 6 12 8zM12 8c2 0 3.5-1 3.5-2.5S13.5 3 12 3.5 12 6 12 8z" />
      <Rect x={3} y={8} width={18} height={13} rx={1} />
      <Path d="M12 8v13" />
    </Svg>
  ),
};

const SLIDE_COUNT = onboardingSlides.length;

/**
 * Phase 3 — Onboarding.
 *
 * Ports INDEX.HTML's `#onboardingView` (~line 1031): three slides (queue/line,
 * services-in-one-place, points/rewards), a dot indicator, and Next/Skip
 * actions. Slides are shown one at a time (not a swipeable carousel — the
 * source has no touch/swipe handling, only tap-driven Next/Skip, preserved
 * as-is here).
 *
 * Entering this screen already gets the source's whole-view fade (the
 * `gsap.fromTo(onboarding,{opacity:0},...)` in `enterOnboarding()`) for free
 * from RootNavigator's `animation:'fade'` on this route (set in Phase 2).
 * What's implemented here is the source's PER-SLIDE entrance tween
 * (`goToObStep()`'s `gsap.fromTo(slide,{opacity:0,y:14},{opacity:1,y:0,
 * duration:.4,ease:'power2.out'})`), which also fires for the first slide on
 * mount (the source calls `goToObStep(0)` as part of `enterOnboarding()`).
 */
export function OnboardingScreen() {
  const { colors, spacing, shadows, font, fontSize } = useTheme();
  const navigation = useNavigation<NativeStackNavigationProp<RootStackParamList, 'Onboarding'>>();
  const reducedMotion = useReducedMotion();
  const [step, setStep] = useState(0);

  const opacity = useSharedValue(reducedMotion ? 1 : 0);
  const translateY = useSharedValue(reducedMotion ? 0 : 14);

  useEffect(() => {
    if (reducedMotion) {
      opacity.value = 1;
      translateY.value = 0;
      return;
    }
    opacity.value = 0;
    translateY.value = 14;
    opacity.value = withTiming(1, { duration: 400, easing: Easing.out(Easing.quad) });
    translateY.value = withTiming(0, { duration: 400, easing: Easing.out(Easing.quad) });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [step, reducedMotion]);

  const slideStyle = useAnimatedStyle(() => ({
    opacity: opacity.value,
    transform: [{ translateY: translateY.value }],
  }));

  // Ports `enterHome()` — an immediate, un-delayed transition (unlike Auth's
  // post-toast 900ms delay, there's no toast here to wait out).
  const goToHome = () => navigation.replace('Tabs', { screen: 'Home' });

  const handleNext = () => {
    if (step === SLIDE_COUNT - 1) {
      goToHome();
      return;
    }
    setStep((s) => Math.min(SLIDE_COUNT - 1, s + 1));
  };

  const slide = onboardingSlides[step];
  const isLast = step === SLIDE_COUNT - 1;

  return (
    <SafeAreaView edges={['top', 'bottom']} style={[styles.flex, { backgroundColor: colors.bg }]}>
      <Ambient />
      <View style={[styles.content, { paddingHorizontal: spacing.xxl, zIndex: 1 }]}>
        <View style={styles.dots}>
          {onboardingSlides.map((s, i) => (
            <View
              key={s.id}
              style={[
                styles.dot,
                {
                  width: i === step ? 20 : 7,
                  borderRadius: i === step ? 4 : 999,
                  backgroundColor: i === step ? colors.blueLight : colors.border,
                },
              ]}
            />
          ))}
        </View>

        <View style={styles.slideArea}>
          <Animated.View style={[styles.slide, slideStyle]}>
            <LinearGradient colors={slide.grad} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={[styles.iconWrap, shadows.brandGlow]}>
              {SLIDE_ICONS[slide.id]}
            </LinearGradient>
            <Text
              style={{
                fontFamily: font.poppinsExtraBold,
                fontSize: fontSize.xl + 4,
                color: colors.textPrimary,
                textAlign: 'center',
                lineHeight: (fontSize.xl + 4) * 1.2,
                marginBottom: 12,
              }}
            >
              {slide.headline}
            </Text>
            <Text
              style={{
                fontFamily: font.interRegular,
                fontSize: fontSize.lg,
                color: colors.textSecondary,
                textAlign: 'center',
                lineHeight: fontSize.lg * 1.55,
                maxWidth: 270,
              }}
            >
              {slide.desc}
            </Text>
          </Animated.View>
        </View>

        <View style={{ marginTop: spacing.lg }}>
          <Button label={isLast ? 'Get Started' : 'Next'} onPress={handleNext} />
          <Button label="Skip for now" variant="text" onPress={goToHome} />
        </View>
      </View>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  flex: { flex: 1 },
  content: { flex: 1, paddingTop: 22, paddingBottom: 26 },
  dots: { flexDirection: 'row', justifyContent: 'center', gap: 6, paddingBottom: 18 },
  dot: { height: 7 },
  slideArea: { flex: 1 },
  slide: { flex: 1, alignItems: 'center', justifyContent: 'center' },
  iconWrap: { width: 112, height: 112, borderRadius: 28, alignItems: 'center', justifyContent: 'center', marginBottom: 26 },
});
