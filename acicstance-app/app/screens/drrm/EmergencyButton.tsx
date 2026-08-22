import React from 'react';
import { Pressable, StyleSheet, Text } from 'react-native';
import Svg, { Circle, Line, Path } from 'react-native-svg';
import Animated, { useAnimatedStyle, useSharedValue, withTiming } from 'react-native-reanimated';
import { useTheme } from '../../theme';

interface EmergencyButtonProps {
  onPress: () => void;
}

/** Ports `.drrm-emergency-btn` (~line 855) — the full-width red CTA at the
 * top of DRRM, rendered above everything else per the source's own
 * "action-first" framing. A one-off, not built on the shared `Button`
 * component (`Button` has no emergency-red variant and this is the only
 * screen that needs one). */
export function EmergencyButton({ onPress }: EmergencyButtonProps) {
  const { colors, radii, font, fontSize } = useTheme();
  const scale = useSharedValue(1);
  const animatedStyle = useAnimatedStyle(() => ({ transform: [{ scale: scale.value }] }));

  return (
    <Pressable
      onPress={onPress}
      onPressIn={() => (scale.value = withTiming(0.97, { duration: 100 }))}
      onPressOut={() => (scale.value = withTiming(1, { duration: 120 }))}
    >
      <Animated.View
        style={[
          animatedStyle,
          styles.btn,
          { backgroundColor: colors.emergency, borderRadius: radii.md, paddingVertical: 16 },
        ]}
      >
        <Svg width={18} height={18} viewBox="0 0 24 24" fill="none" stroke="#fff" strokeWidth={2}>
          <Path d="M12 2L1 21h22z" />
          <Line x1={12} y1={9} x2={12} y2={14} />
          <Circle cx={12} cy={17.4} r={0.1} fill="#fff" />
        </Svg>
        <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.lg, color: '#fff', letterSpacing: 0.3 }}>
          GET EMERGENCY ASSISTANCE →
        </Text>
      </Animated.View>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  btn: { flexDirection: 'row', alignItems: 'center', justifyContent: 'center', gap: 10 },
});
