import React, { useState } from 'react';
import { Pressable, StyleSheet } from 'react-native';
import Svg, { Circle, Path } from 'react-native-svg';
import { useTheme } from '../../theme';
import { FormField } from './FormField';

interface PasswordFieldProps {
  label: string;
  placeholder: string;
  error: string;
  invalid?: boolean;
  value: string;
  onChangeText: (text: string) => void;
}

/**
 * Ports the source's password `.field` + `.pw-toggle`. Note: the source reuses
 * the SAME open-eye icon for both the shown and hidden states (only
 * `type`/`aria-label` change, not the glyph) — preserved here rather than
 * swapping in an eye-off icon, which the source never does.
 */
export function PasswordField({ label, placeholder, error, invalid, value, onChangeText }: PasswordFieldProps) {
  const { colors } = useTheme();
  const [visible, setVisible] = useState(false);

  return (
    <FormField
      label={label}
      placeholder={placeholder}
      error={error}
      invalid={invalid}
      value={value}
      onChangeText={onChangeText}
      secureTextEntry={!visible}
      autoCapitalize="none"
      autoCorrect={false}
      rightAccessory={
        <Pressable
          onPress={() => setVisible((v) => !v)}
          accessibilityLabel={visible ? 'Hide password' : 'Show password'}
          hitSlop={8}
          style={styles.toggle}
        >
          <Svg width={18} height={18} viewBox="0 0 24 24" fill="none" stroke={colors.textTertiary} strokeWidth={2}>
            <Path d="M1 12s4-7 11-7 11 7 11 7-4 7-11 7-11-7-11-7z" strokeLinecap="round" strokeLinejoin="round" />
            <Circle cx={12} cy={12} r={3} />
          </Svg>
        </Pressable>
      }
    />
  );
}

const styles = StyleSheet.create({
  toggle: { position: 'absolute', right: 12, padding: 4 },
});
