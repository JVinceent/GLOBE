import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { useTheme } from '../../theme';

interface ProfileHeaderProps {
  /** first-name greeting, e.g. "Hello, Michael" / "Hello, Guest" */
  name: string;
  /** "SR-24-01059 · BSIT" for a signed-in student, or the guest prompt */
  sub: string;
  /** single uppercase initial shown in the avatar circle */
  initial: string;
}

/** Ports `.profile-id` (~line 1200) — the centered avatar/name/sub block at
 * the top of Profile. `updateProfileView()` (~line 2068) computes all three
 * props from `currentUser`; this component just renders them. */
export function ProfileHeader({ name, sub, initial }: ProfileHeaderProps) {
  const { colors, spacing, shadows, font, fontSize } = useTheme();

  return (
    <View style={[styles.wrap, { paddingHorizontal: spacing.xxl, paddingBottom: spacing.xl }]}>
      <LinearGradient
        colors={[colors.blueLight, colors.blueDeep]}
        start={{ x: 0, y: 0 }}
        end={{ x: 1, y: 1 }}
        style={[styles.avatar, shadows.brandGlow]}
      >
        <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.display, color: '#fff' }}>{initial}</Text>
      </LinearGradient>
      <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.xl, color: colors.textPrimary }}>{name}</Text>
      <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.base, color: colors.textSecondary, marginTop: 3 }}>
        {sub}
      </Text>
    </View>
  );
}

const styles = StyleSheet.create({
  wrap: { alignItems: 'center', paddingTop: 8 },
  avatar: { width: 76, height: 76, borderRadius: 38, alignItems: 'center', justifyContent: 'center', marginBottom: 12 },
});
