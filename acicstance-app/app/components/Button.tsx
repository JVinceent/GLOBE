import React from 'react';
import { ActivityIndicator, GestureResponderEvent, Pressable, StyleSheet, Text } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import Animated, { useAnimatedStyle, useSharedValue, withTiming } from 'react-native-reanimated';
import { useTheme } from '../theme';

type ButtonVariant = 'primary' | 'secondary' | 'text';

interface ButtonProps {
  label: string;
  onPress?: (e: GestureResponderEvent) => void;
  variant?: ButtonVariant;
  disabled?: boolean;
  loading?: boolean;
  fullWidth?: boolean;
}

/**
 * Ports `.btn-primary` (brand gradient pill), `.btn-guest` (flat surface pill), and
 * the plain-text link buttons (`.forgot-link`, `.ob-skip`) scattered through the
 * source. Press feedback mirrors the source's `:active{transform:scale(.97)}`
 * tap-feedback rule via Reanimated instead of CSS.
 */
export function Button({ label, onPress, variant = 'primary', disabled, loading, fullWidth = true }: ButtonProps) {
  const { colors, radii, spacing, shadows, font, fontSize } = useTheme();
  const scale = useSharedValue(1);
  const animatedStyle = useAnimatedStyle(() => ({ transform: [{ scale: scale.value }] }));

  const handlePressIn = () => {
    scale.value = withTiming(0.97, { duration: 100 });
  };
  const handlePressOut = () => {
    scale.value = withTiming(1, { duration: 120 });
  };

  if (variant === 'text') {
    return (
      <Pressable onPress={onPress} onPressIn={handlePressIn} onPressOut={handlePressOut} disabled={disabled}>
        <Animated.Text
          style={[
            animatedStyle,
            styles.textOnly,
            { color: colors.textTertiary, fontFamily: font.interSemiBold, fontSize: fontSize.base },
          ]}
        >
          {label}
        </Animated.Text>
      </Pressable>
    );
  }

  const content = loading ? (
    <ActivityIndicator color={variant === 'primary' ? '#fff' : colors.textPrimary} />
  ) : (
    <Text
      style={[
        styles.label,
        { fontFamily: font.interBold, fontSize: fontSize.lg },
        variant === 'primary' ? { color: '#fff' } : { color: colors.textPrimary },
      ]}
    >
      {label}
    </Text>
  );

  return (
    <Pressable onPress={onPress} onPressIn={handlePressIn} onPressOut={handlePressOut} disabled={disabled || loading}>
      {variant === 'primary' ? (
        <Animated.View style={[animatedStyle, fullWidth && styles.fullWidth, shadows.brandGlow, disabled && styles.disabled]}>
          <LinearGradient
            colors={[colors.blueMid, colors.blueDeep]}
            start={{ x: 0, y: 0 }}
            end={{ x: 1, y: 1 }}
            style={[styles.pill, { borderRadius: radii.sm, paddingVertical: spacing.lg }]}
          >
            {content}
          </LinearGradient>
        </Animated.View>
      ) : (
        <Animated.View
          style={[
            animatedStyle,
            fullWidth && styles.fullWidth,
            styles.pill,
            shadows.card,
            {
              backgroundColor: colors.surface,
              borderRadius: radii.sm,
              paddingVertical: spacing.lg,
            },
            disabled && styles.disabled,
          ]}
        >
          {content}
        </Animated.View>
      )}
    </Pressable>
  );
}

const styles = StyleSheet.create({
  fullWidth: { width: '100%' },
  pill: { alignItems: 'center', justifyContent: 'center' },
  label: { textAlign: 'center' },
  textOnly: { textAlign: 'center', paddingVertical: 8 },
  disabled: { opacity: 0.6 },
});
