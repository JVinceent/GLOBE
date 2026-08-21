import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import Svg, { Path } from 'react-native-svg';
import { useTheme } from '../theme';

interface SectionHeaderProps {
  title: string;
  /** 'small' matches `.section-header.small` — uppercase eyebrow style used for
   * Quick Access / Services / Check This Out. Default matches the larger Poppins
   * section titles. */
  variant?: 'default' | 'small';
  actionLabel?: string;
  onAction?: () => void;
  /** true inside `.events-section` (Check This Out), which sits on a solid blue
   * card and needs white text instead of the default themed colors. */
  onTint?: boolean;
}

/** Ports `.section-header` (+ its `.small` and `.view-more-link` variants). */
export function SectionHeader({ title, variant = 'default', actionLabel, onAction, onTint }: SectionHeaderProps) {
  const { colors, spacing, font, fontSize, letterSpacing } = useTheme();
  const titleColor = onTint ? '#fff' : colors.textPrimary;
  const actionColor = onTint ? '#fff' : colors.blueLight;

  return (
    <View style={[styles.row, { paddingHorizontal: spacing.xxl, marginTop: spacing.sm }]}>
      <Text
        style={
          variant === 'small'
            ? { fontFamily: font.interBold, fontSize: fontSize.sm, color: onTint ? '#fff' : colors.textTertiary, textTransform: 'uppercase', letterSpacing: letterSpacing.wider }
            : { fontFamily: font.poppinsExtraBold, fontSize: fontSize.xl, color: titleColor }
        }
      >
        {title}
      </Text>
      {actionLabel ? (
        <Pressable onPress={onAction} style={styles.actionRow} hitSlop={8}>
          <Text style={{ fontFamily: font.interBold, fontSize: fontSize.sm, color: actionColor, marginRight: 4 }}>
            {actionLabel}
          </Text>
          <Svg width={13} height={13} viewBox="0 0 24 24" fill="none" stroke={actionColor} strokeWidth={2.5}>
            <Path d="M5 12h14M13 6l6 6-6 6" strokeLinecap="round" strokeLinejoin="round" />
          </Svg>
        </Pressable>
      ) : null}
    </View>
  );
}

const styles = StyleSheet.create({
  row: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingBottom: 10 },
  actionRow: { flexDirection: 'row', alignItems: 'center' },
});
