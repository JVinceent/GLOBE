import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { useTheme } from '../theme';

interface EmptyStateProps {
  title: string;
  subtitle?: string;
}

/** Ports `.ss-empty-note` (dashed-border empty-cart placeholder) — the source's one
 * concrete empty state (School Supplies with nothing selected yet). Reused for any
 * other "nothing here yet" list state introduced in later phases. */
export function EmptyState({ title, subtitle }: EmptyStateProps) {
  const { colors, radii, spacing, font, fontSize } = useTheme();

  return (
    <View style={[styles.wrap, { borderColor: colors.border, borderRadius: radii.md, padding: spacing.xl }]}>
      <Text style={{ fontFamily: font.poppinsBold, fontSize: fontSize.md, color: colors.textSecondary, marginBottom: 4 }}>
        {title}
      </Text>
      {subtitle ? (
        <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.base, color: colors.textTertiary, textAlign: 'center' }}>
          {subtitle}
        </Text>
      ) : null}
    </View>
  );
}

const styles = StyleSheet.create({
  wrap: { borderWidth: 1.5, borderStyle: 'dashed', alignItems: 'center' },
});
