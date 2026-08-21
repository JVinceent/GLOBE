import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import Svg, { Path } from 'react-native-svg';
import { useTheme } from '../theme';

interface ProfileRowProps {
  icon: React.ReactNode;
  title: string;
  subtitle?: string;
  onPress?: () => void;
  /** renders in place of the chevron — used for the Dark Mode / Push Notifications rows */
  trailing?: React.ReactNode;
  /** ports `.profile-row.logout` — red icon + label */
  destructive?: boolean;
  isLast?: boolean;
}

/** Ports `.profile-row` — the icon+text(+chevron) list row reused by Profile
 * (Personal Information / Support / Settings sections) and the Services directory
 * list (via the same row shape, see Phase 8's shared-destination requirement). */
export function ProfileRow({ icon, title, subtitle, onPress, trailing, destructive, isLast }: ProfileRowProps) {
  const { colors, spacing, font, fontSize } = useTheme();

  return (
    <Pressable
      onPress={onPress}
      disabled={!onPress}
      style={[styles.row, { paddingVertical: spacing.lg, paddingHorizontal: spacing.xl }, !isLast && { borderBottomWidth: 1, borderBottomColor: colors.border }]}
    >
      <View style={[styles.icon, { backgroundColor: colors.surface2 }]}>{icon}</View>
      <View style={styles.textCol}>
        <Text style={{ fontFamily: font.interBold, fontSize: fontSize.md, color: destructive ? colors.error : colors.textPrimary }}>
          {title}
        </Text>
        {subtitle ? (
          <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.sm, color: colors.textSecondary, marginTop: 1 }}>
            {subtitle}
          </Text>
        ) : null}
      </View>
      {trailing ?? (
        onPress ? (
          <Svg width={15} height={15} viewBox="0 0 24 24" fill="none" stroke={colors.textTertiary} strokeWidth={2.3}>
            <Path d="M9 6l6 6-6 6" strokeLinecap="round" strokeLinejoin="round" />
          </Svg>
        ) : null
      )}
    </Pressable>
  );
}

const styles = StyleSheet.create({
  row: { flexDirection: 'row', alignItems: 'center', gap: 12 },
  icon: { width: 34, height: 34, borderRadius: 10, alignItems: 'center', justifyContent: 'center' },
  textCol: { flex: 1, minWidth: 0 },
});
