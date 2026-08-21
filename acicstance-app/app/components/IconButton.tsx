import React from 'react';
import { GestureResponderEvent, Pressable, StyleSheet } from 'react-native';
import Animated, { useAnimatedStyle, useSharedValue, withTiming } from 'react-native-reanimated';
import { useTheme } from '../theme';

interface IconButtonProps {
  children: React.ReactNode;
  onPress?: (e: GestureResponderEvent) => void;
  /** 'circle' matches `.fb-back` (drill-down back button); 'tile' matches
   * `.print-edit-btn` (small square icon toggle). */
  shape?: 'circle' | 'tile';
  active?: boolean;
  size?: number;
  accessibilityLabel?: string;
}

/** Ports the small circular/square icon-only buttons repeated across every drill-down
 * header and inline control in the source (`.fb-back`, `.print-edit-btn`, `.pw-toggle`). */
export function IconButton({ children, onPress, shape = 'circle', active, size = 34, accessibilityLabel }: IconButtonProps) {
  const { colors, radii, shadows } = useTheme();
  const scale = useSharedValue(1);
  const animatedStyle = useAnimatedStyle(() => ({ transform: [{ scale: scale.value }] }));

  return (
    <Pressable
      accessibilityRole="button"
      accessibilityLabel={accessibilityLabel}
      onPress={onPress}
      onPressIn={() => (scale.value = withTiming(0.9, { duration: 90 }))}
      onPressOut={() => (scale.value = withTiming(1, { duration: 110 }))}
    >
      <Animated.View
        style={[
          animatedStyle,
          styles.base,
          {
            width: size,
            height: size,
            borderRadius: shape === 'circle' ? size / 2 : radii.sm,
            backgroundColor: active ? colors.blueLight : colors.surface,
          },
          !active && shadows.card,
        ]}
      >
        {children}
      </Animated.View>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  base: { alignItems: 'center', justifyContent: 'center' },
});
