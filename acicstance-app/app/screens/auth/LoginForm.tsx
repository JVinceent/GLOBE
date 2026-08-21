import React, { useState } from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { useTheme } from '../../theme';
import { useAuthStore } from '../../state/authStore';
import { showToast } from '../../state/toastStore';
import { Button } from '../../components/Button';
import { FormField } from './FormField';
import { PasswordField } from './PasswordField';

interface LoginFormProps {
  onSuccess: (name: string) => void;
}

/** Ports `#loginForm`. */
export function LoginForm({ onSuccess }: LoginFormProps) {
  const { colors, spacing, font, fontSize } = useTheme();
  const login = useAuthStore((s) => s.login);

  const [sr, setSr] = useState('');
  const [password, setPassword] = useState('');
  const [invalidSr, setInvalidSr] = useState(false);
  const [invalidPw, setInvalidPw] = useState(false);

  const handleSubmit = () => {
    const trimmedSr = sr.trim();
    const srInvalid = !trimmedSr;
    const pwInvalid = !password;
    setInvalidSr(srInvalid);
    setInvalidPw(pwInvalid);
    if (srInvalid || pwInvalid) return;

    const result = login(trimmedSr, password);
    if (!result.ok) {
      showToast('No matching profile — try Sign Up instead.', 'error');
      return;
    }
    const firstName = result.user!.name.trim().split(' ')[0];
    showToast(`Welcome back, ${firstName}.`, 'success');
    onSuccess(firstName);
  };

  return (
    <View style={{ gap: spacing.md }}>
      <FormField
        label="SR Code"
        placeholder="21-00000"
        value={sr}
        onChangeText={(t) => {
          setSr(t);
          if (invalidSr) setInvalidSr(false);
        }}
        invalid={invalidSr}
        error="Enter your SR Code."
        autoCapitalize="characters"
        autoCorrect={false}
      />
      <PasswordField
        label="Password"
        placeholder="••••••••"
        value={password}
        onChangeText={(t) => {
          setPassword(t);
          if (invalidPw) setInvalidPw(false);
        }}
        invalid={invalidPw}
        error="Enter your password."
      />
      <View style={{ marginTop: spacing.xs }}>
        <Button label="Log In" onPress={handleSubmit} />
      </View>
      <Pressable
        style={styles.forgot}
        onPress={() => showToast('Ask a CICS officer at the booth to reset it for you.')}
      >
        <Text style={{ fontFamily: font.interMedium, fontSize: fontSize.sm, color: colors.textTertiary }}>
          Forgot password?
        </Text>
      </Pressable>
    </View>
  );
}

const styles = StyleSheet.create({
  forgot: { alignSelf: 'center', paddingTop: 2 },
});
