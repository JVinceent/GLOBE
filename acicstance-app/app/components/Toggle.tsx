import React, { useEffect } from 'react';
import { Platform, Pressable, StyleSheet, View } from 'react-native';
import Animated, { useAnimatedStyle, useSharedValue, withTiming } from 'react-native-reanimated';
import { LinearGradient } from 'expo-linear-gradient';
import { useTheme } from '../theme';

interface ToggleProps {
  value: boolean;
  onValueChange?: (value: boolean) => void;
  disabled?: boolean;
  accessibilityLabel?: string;
}

/** Ports `.toggle-switch`/`.toggle-track`/`.toggle-knob` (~line 675) — the
 * pill switch used for Dark Mode and (disabled/checked, a static display-only
 * stub) Push Notifications in Profile > Settings. `checked` swaps the track
 * to the brand gradient and slides the knob from left to right, exactly the
 * source's `input:checked + .toggle-track` rule. */
export function Toggle({ value, onValueChange, disabled, accessibilityLabel }: ToggleProps) {
  const { colors } = useTheme();
  const knobX = useSharedValue(value ? 18 : 0);

  useEffect(() => {
    knobX.value = withTiming(value ? 18 : 0, { duration: 200 });
  }, [value, knobX]);

  const knobStyle = useAnimatedStyle(() => ({ transform: [{ translateX: knobX.value }] }));

  return (
    <Pressable
      accessibilityRole="switch"
      accessibilityState={{ checked: value, disabled: !!disabled }}
      // react-native-web's Pressable doesn't reliably reflect
      // accessibilityState.checked as `aria-checked` (verified empirically —
      // it renders role="switch" with no aria-checked attribute at all);
      // the RN 0.71+ `aria-*` props map straight to the DOM attribute on
      // web and are a native no-op, so pass both rather than one or the
      // other.
      aria-checked={value}
      aria-disabled={!!disabled}
      accessibilityLabel={accessibilityLabel}
      disabled={disabled}
      onPress={() => onValueChange?.(!value)}
      style={disabled && styles.disabled}
    >
      <View style={[styles.track, { backgroundColor: colors.surface3, overflow: 'hidden' }]}>
        {value ? (
          <LinearGradient
            colors={[colors.blueMid, colors.blueDeep]}
            start={{ x: 0, y: 0 }}
            end={{ x: 1, y: 1 }}
            style={StyleSheet.absoluteFill}
          />
        ) : null}
        <Animated.View style={[styles.knob, knobStyle]} />
      </View>
    </Pressable>
  );
}

// react-native-web deprecates shadowColor/shadowOffset/shadowOpacity/shadowRadius
// in favor of the CSS `boxShadow` shorthand (same reasoning as app/theme/shadows.ts) —
// this one knob shadow is small/local enough not to warrant a theme-level preset.
const knobShadow = Platform.select({
  web: { boxShadow: '0px 2px 5px rgba(0,0,0,0.3)' },
  default: { shadowColor: '#000', shadowOffset: { width: 0, height: 2 }, shadowOpacity: 0.3, shadowRadius: 5, elevation: 2 },
});

const styles = StyleSheet.create({
  track: { width: 44, height: 26, borderRadius: 999, justifyContent: 'center' },
  knob: {
    position: 'absolute',
    top: 3,
    left: 3,
    width: 20,
    height: 20,
    borderRadius: 10,
    backgroundColor: '#fff',
    ...knobShadow,
  },
  disabled: { opacity: 0.6 },
});
