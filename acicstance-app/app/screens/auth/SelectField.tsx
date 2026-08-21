import React, { useState } from 'react';
import { Modal, Pressable, StyleSheet, Text, View } from 'react-native';
import Svg, { Path } from 'react-native-svg';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { useTheme } from '../../theme';

interface SelectFieldProps {
  label: string;
  placeholder: string;
  error: string;
  invalid?: boolean;
  value: string;
  options: readonly string[];
  onChange: (value: string) => void;
}

/**
 * Ports the source's `<select id="signup-program">` (no native RN equivalent
 * to a browser `<select>`) as a field-styled button that opens a simple
 * option-list modal — same label/placeholder/error/invalid contract as
 * FormField so it drops into the same form layout.
 */
export function SelectField({ label, placeholder, error, invalid, value, options, onChange }: SelectFieldProps) {
  const { colors, radii, spacing, shadows, font, fontSize } = useTheme();
  const insets = useSafeAreaInsets();
  const [open, setOpen] = useState(false);

  return (
    <View style={styles.field}>
      <Text style={{ fontFamily: font.interSemiBold, fontSize: fontSize.sm, color: colors.textSecondary }}>{label}</Text>
      <Pressable
        onPress={() => setOpen(true)}
        accessibilityRole="button"
        style={[
          styles.trigger,
          shadows.card,
          {
            backgroundColor: colors.surface,
            borderRadius: radii.sm,
            paddingVertical: spacing.lg,
            paddingHorizontal: spacing.lg,
            borderWidth: 1.5,
            borderColor: invalid ? colors.error : 'transparent',
          },
        ]}
      >
        <Text
          style={{
            fontFamily: font.interMedium,
            fontSize: fontSize.lg,
            color: value ? colors.textPrimary : colors.textTertiary,
          }}
        >
          {value || placeholder}
        </Text>
        <Svg width={14} height={14} viewBox="0 0 24 24" fill="none" stroke={colors.textSecondary} strokeWidth={2.5}>
          <Path d="M6 9l6 6 6-6" strokeLinecap="round" strokeLinejoin="round" />
        </Svg>
      </Pressable>
      {invalid && error ? (
        <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.sm, color: colors.error }}>{error}</Text>
      ) : null}

      <Modal visible={open} transparent animationType="fade" onRequestClose={() => setOpen(false)}>
        <Pressable style={styles.backdrop} onPress={() => setOpen(false)}>
          <View
            style={[
              styles.sheet,
              { backgroundColor: colors.surface, borderRadius: radii.md, paddingBottom: insets.bottom + spacing.md },
            ]}
          >
            <Text style={{ fontFamily: font.poppinsBold, fontSize: fontSize.md, color: colors.textPrimary, padding: spacing.xl }}>
              {label}
            </Text>
            {options.map((opt) => (
              <Pressable
                key={opt}
                onPress={() => {
                  onChange(opt);
                  setOpen(false);
                }}
                style={[styles.option, { borderTopColor: colors.border }]}
              >
                <Text
                  style={{
                    fontFamily: opt === value ? font.interBold : font.interRegular,
                    fontSize: fontSize.lg,
                    color: opt === value ? colors.blueLight : colors.textPrimary,
                  }}
                >
                  {opt}
                </Text>
              </Pressable>
            ))}
          </View>
        </Pressable>
      </Modal>
    </View>
  );
}

const styles = StyleSheet.create({
  field: { gap: 6 },
  trigger: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  backdrop: { flex: 1, justifyContent: 'flex-end', backgroundColor: 'rgba(0,0,0,0.4)' },
  sheet: {},
  option: { paddingVertical: 16, paddingHorizontal: 22, borderTopWidth: 1 },
});
