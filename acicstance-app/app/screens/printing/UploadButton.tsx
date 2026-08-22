import React from 'react';
import { Pressable, StyleSheet, Text } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { useTheme } from '../../theme';
import { SERVICE_ICONS } from '../home/icons';

interface UploadButtonProps {
  fileName: string | null;
  onPress: () => void;
}

/** Ports `.print-upload` (~line 741) — tapping it opens the device's file
 * picker (`expo-document-picker`, this phase's one new dependency — a
 * stock Expo SDK package, not a custom native module). Local file selection
 * only, matching Migration.md Phase 11's "local file selection ... not
 * backend printing". */
export function UploadButton({ fileName, onPress }: UploadButtonProps) {
  const { colors, radii, spacing, font, fontSize } = useTheme();
  const hasFile = !!fileName;

  return (
    <Pressable
      onPress={onPress}
      style={[
        styles.wrap,
        {
          borderRadius: radii.md,
          paddingVertical: 26,
          paddingHorizontal: spacing.xl,
          backgroundColor: colors.surface,
          borderColor: hasFile ? colors.blueLight : colors.border,
          borderStyle: hasFile ? 'solid' : 'dashed',
        },
      ]}
    >
      <LinearGradient
        colors={[colors.blueMid, colors.blueDeep]}
        start={{ x: 0, y: 0 }}
        end={{ x: 1, y: 1 }}
        style={[styles.icon, { borderRadius: 12, marginBottom: 4 }]}
      >
        {SERVICE_ICONS.printing}
      </LinearGradient>
      <Text style={{ fontFamily: font.poppinsBold, fontSize: fontSize.md, color: colors.textPrimary }} numberOfLines={1}>
        {fileName ?? 'Tap to select a file'}
      </Text>
      <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.sm, color: colors.textTertiary }}>
        PDF, DOCX, or image · up to 20MB
      </Text>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  wrap: { width: '100%', alignItems: 'center', gap: 6, borderWidth: 1.5 },
  icon: { width: 44, height: 44, alignItems: 'center', justifyContent: 'center' },
});
