import React from 'react';
import { StyleSheet, Text, TextInput, TextInputProps, View } from 'react-native';
import { useTheme } from '../../theme';

interface FormFieldProps extends Omit<TextInputProps, 'style'> {
  label: string;
  error?: string;
  /** true once the field has failed validation on submit — ports `.field.invalid` */
  invalid?: boolean;
  /** content rendered inside the input's right edge (used by PasswordField's eye toggle) */
  rightAccessory?: React.ReactNode;
}

/** Ports the source's `.field` — a labeled text input with a submit-triggered
 * (not live) validation error, reused by every Auth text field. */
export const FormField = React.forwardRef<TextInput, FormFieldProps>(function FormField(
  { label, error, invalid, rightAccessory, ...inputProps },
  ref
) {
  const { colors, radii, spacing, shadows, font, fontSize } = useTheme();

  return (
    <View style={styles.field}>
      <Text style={{ fontFamily: font.interSemiBold, fontSize: fontSize.sm, color: colors.textSecondary }}>{label}</Text>
      <View style={styles.inputWrap}>
        <TextInput
          ref={ref}
          placeholderTextColor={colors.textTertiary}
          style={[
            styles.input,
            shadows.card,
            {
              backgroundColor: colors.surface,
              borderRadius: radii.sm,
              paddingVertical: spacing.lg,
              paddingHorizontal: spacing.lg,
              paddingRight: rightAccessory ? 44 : spacing.lg,
              fontFamily: font.interMedium,
              fontSize: fontSize.lg,
              color: colors.textPrimary,
              borderWidth: 1.5,
              borderColor: invalid ? colors.error : 'transparent',
            },
          ]}
          {...inputProps}
        />
        {rightAccessory}
      </View>
      {invalid && error ? (
        <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.sm, color: colors.error }}>{error}</Text>
      ) : null}
    </View>
  );
});

const styles = StyleSheet.create({
  field: { gap: 6 },
  inputWrap: { position: 'relative', justifyContent: 'center' },
  input: {},
});
