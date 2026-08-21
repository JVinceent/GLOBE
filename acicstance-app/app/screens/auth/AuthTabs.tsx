import React, { useEffect } from 'react';
import { Pressable, StyleSheet, Text } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import Animated, { Easing, useAnimatedStyle, useSharedValue, withTiming } from 'react-native-reanimated';
import { useTheme } from '../../theme';

export type AuthTab = 'login' | 'signup';

interface AuthTabsProps {
  active: AuthTab;
  onChange: (tab: AuthTab) => void;
}

/**
 * Ports `.auth-tabs`/`.tab-pill` (Log In / Sign Up toggle).
 *
 * NOTE: INDEX.HTML has a real CSS bug here — `.auth-tabs` never declares
 * `position:relative`, so `.tab-pill` (`position:absolute`) sizes itself
 * against the wrong ancestor and renders as a giant vertical blob instead of
 * a small sliding indicator (verified during Phase 0's reference capture,
 * see app/testing/README.md). This implementation intentionally does NOT
 * reproduce that bug — the pill is correctly constrained to this tab bar,
 * which is the evidently-intended design given the surrounding CSS
 * (`width:calc(50% - 4px)`, `height:calc(100% - 8px)` against a ~44px bar).
 *
 * The pill's `left`/`width` are percentages of the row's PADDED content box
 * (RN, like web, positions `absolute` children inside the parent's padding
 * edge), so the 4px inset on every side falls out for free from the row's
 * own `padding:4` — no manual measurement needed.
 */
export function AuthTabs({ active, onChange }: AuthTabsProps) {
  const { colors, spacing, shadows, font, fontSize } = useTheme();
  const progress = useSharedValue(active === 'signup' ? 1 : 0);

  useEffect(() => {
    progress.value = withTiming(active === 'signup' ? 1 : 0, { duration: 320, easing: Easing.out(Easing.cubic) });
  }, [active, progress]);

  const pillStyle = useAnimatedStyle(() => ({
    left: `${progress.value * 50}%`,
  }));

  // Light mode's pill gradient reads better with white text; dark mode's
  // lighter cyan-to-blue pill reads better with near-black text — ports the
  // source's `body.light-mode .auth-tab.active{color:#fff}` override exactly.
  const activeColor = colors.mode === 'dark' ? '#04060b' : '#ffffff';

  return (
    <Animated.View style={[styles.wrap, shadows.card, { backgroundColor: colors.surface }]}>
      <Animated.View style={[styles.pill, pillStyle]}>
        <LinearGradient
          colors={[colors.blueLight, colors.blueMid]}
          start={{ x: 0, y: 0 }}
          end={{ x: 1, y: 1 }}
          style={StyleSheet.absoluteFill}
        />
      </Animated.View>
      {(['login', 'signup'] as const).map((tab) => (
        <Pressable
          key={tab}
          onPress={() => onChange(tab)}
          style={[styles.tab, { paddingVertical: spacing.lg }]}
          accessibilityRole="tab"
          accessibilityState={{ selected: active === tab }}
        >
          <Text
            style={{
              textAlign: 'center',
              fontFamily: font.interBold,
              fontSize: fontSize.base,
              color: active === tab ? activeColor : colors.textSecondary,
            }}
          >
            {tab === 'login' ? 'Log In' : 'Sign Up'}
          </Text>
        </Pressable>
      ))}
    </Animated.View>
  );
}

const styles = StyleSheet.create({
  wrap: { flexDirection: 'row', borderRadius: 999, padding: 4, position: 'relative' },
  tab: { flex: 1, zIndex: 1 },
  pill: { position: 'absolute', top: 0, bottom: 0, width: '50%', borderRadius: 999, overflow: 'hidden' },
});
