import React from 'react';
import { StyleSheet, View, ViewStyle } from 'react-native';
import { useTheme } from '../theme';

interface CardProps {
  children: React.ReactNode;
  /** 'md' matches the generic `.rw-card`/`.inv-cat-row` radius; 'lg' matches the
   * rounder "premium card" face used by Notifications/Rewards (ns-card, rw-balance). */
  radius?: 'md' | 'lg';
  elevated?: boolean;
  style?: ViewStyle;
}

/** Generic surface container — the shared base every flat card in the source sits on. */
export function Card({ children, radius = 'md', elevated = true, style }: CardProps) {
  const { colors, radii, spacing, shadows } = useTheme();

  return (
    <View
      style={[
        styles.base,
        {
          backgroundColor: colors.surface,
          borderRadius: radius === 'lg' ? radii.lg : radii.md,
          padding: spacing.xl,
        },
        elevated && shadows.card,
        style,
      ]}
    >
      {children}
    </View>
  );
}

const styles = StyleSheet.create({
  base: {},
});
