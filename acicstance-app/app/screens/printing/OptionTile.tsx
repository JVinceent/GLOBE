import React from 'react';
import { Pressable, StyleSheet, Text } from 'react-native';
import Animated, { useAnimatedStyle, useSharedValue, withTiming } from 'react-native-reanimated';
import { useTheme } from '../../theme';
import type { PrintTileOption } from '../../data/types';

interface OptionTileProps {
  option: PrintTileOption;
  selected: boolean;
  onPress: () => void;
}

/** Ports `.redeem-tile` + `.redeem-tile.selected` (~line 767) — the
 * selectable option tile used throughout the print settings editor (paper
 * type, color, quality, arrangement, pages). Rewards' `RewardTile` (Phase 6)
 * uses the same base shape but is never selectable, so this is a fresh,
 * selection-aware sibling rather than a shared primitive neither screen
 * fully needs. */
export function OptionTile({ option, selected, onPress }: OptionTileProps) {
  const { colors, radii, spacing, font, fontSize } = useTheme();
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
          styles.tile,
          {
            backgroundColor: selected ? `${colors.blueLight}1A` : colors.surface2,
            borderColor: selected ? colors.blueLight : 'transparent',
            borderRadius: radii.sm,
            padding: spacing.lg,
          },
        ]}
      >
        <Text
          style={{
            fontFamily: font.interBold,
            fontSize: fontSize.base,
            color: selected ? colors.blueLight : colors.textPrimary,
          }}
        >
          {option.name}
        </Text>
      </Animated.View>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  tile: { borderWidth: 1 },
});
