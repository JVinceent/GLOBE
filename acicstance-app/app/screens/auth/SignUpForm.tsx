import React, { useState } from 'react';
import { LayoutChangeEvent, Pressable, StyleSheet, Text, View } from 'react-native';
import Svg, { Path } from 'react-native-svg';
import Animated, { Easing, useAnimatedStyle, useSharedValue, withTiming } from 'react-native-reanimated';
import { useTheme } from '../../theme';
import { useAuthStore } from '../../state/authStore';
import { showToast } from '../../state/toastStore';
import { Button } from '../../components/Button';
import { programOptions } from '../../data/fixtures/onboarding';
import { FormField } from './FormField';
import { PasswordField } from './PasswordField';
import { SelectField } from './SelectField';

interface SignUpFormProps {
  onSuccess: (name: string) => void;
  onDuplicate: () => void;
}

interface FieldErrors {
  name?: boolean;
  sr?: boolean;
  section?: boolean;
  program?: boolean;
  password?: boolean;
}

/** Ports `#signupForm`, including the collapsible "Have a referral code?" field. */
export function SignUpForm({ onSuccess, onDuplicate }: SignUpFormProps) {
  const { colors, spacing, font, fontSize } = useTheme();
  const signup = useAuthStore((s) => s.signup);

  const [name, setName] = useState('');
  const [sr, setSr] = useState('');
  const [section, setSection] = useState('');
  const [program, setProgram] = useState('');
  const [password, setPassword] = useState('');
  const [referral, setReferral] = useState('');
  const [referralOpen, setReferralOpen] = useState(false);
  const [errors, setErrors] = useState<FieldErrors>({});

  const referralHeight = useSharedValue(0);
  const referralMeasured = useSharedValue(0);
  const chevronRotate = useSharedValue(0);

  const onReferralLayout = (e: LayoutChangeEvent) => {
    referralMeasured.value = e.nativeEvent.layout.height;
  };

  const toggleReferral = () => {
    const next = !referralOpen;
    setReferralOpen(next);
    chevronRotate.value = withTiming(next ? 1 : 0, { duration: 200 });
    referralHeight.value = withTiming(next ? referralMeasured.value : 0, {
      duration: 280,
      easing: Easing.out(Easing.cubic),
    });
  };

  const referralAnimStyle = useAnimatedStyle(() => ({ height: referralHeight.value }));
  const chevronStyle = useAnimatedStyle(() => ({ transform: [{ rotate: `${chevronRotate.value * 180}deg` }] }));

  const clearError = (key: keyof FieldErrors) => {
    if (errors[key]) setErrors((e) => ({ ...e, [key]: false }));
  };

  const handleSubmit = () => {
    const trimmedName = name.trim();
    const trimmedSr = sr.trim();
    const trimmedSection = section.trim();
    const nextErrors: FieldErrors = {
      name: !trimmedName,
      sr: !trimmedSr,
      section: !trimmedSection,
      program: !program,
      password: password.length < 8,
    };
    setErrors(nextErrors);
    if (Object.values(nextErrors).some(Boolean)) return;

    const result = signup({
      name: trimmedName,
      sr: trimmedSr,
      section: trimmedSection,
      program,
      password,
      referral: referral.trim() || undefined,
    });

    if (!result.ok) {
      if (result.duplicate) {
        showToast('That SR Code already has a profile — try Log In.', 'error');
        onDuplicate();
      }
      return;
    }

    showToast(referral.trim() ? 'Account created — referral applied!' : 'Account created.', 'success');
    onSuccess(trimmedName.split(' ')[0]);
  };

  return (
    <View style={{ gap: spacing.md }}>
      <FormField
        label="Full name"
        placeholder="Juan Dela Cruz"
        value={name}
        onChangeText={(t) => {
          setName(t);
          clearError('name');
        }}
        invalid={errors.name}
        error="Enter your name."
        autoCapitalize="words"
      />
      <FormField
        label="SR Code"
        placeholder="21-00000"
        value={sr}
        onChangeText={(t) => {
          setSr(t);
          clearError('sr');
        }}
        invalid={errors.sr}
        error="Enter a valid SR Code."
        autoCapitalize="characters"
        autoCorrect={false}
      />
      <FormField
        label="Section"
        placeholder="BSCS 3A"
        value={section}
        onChangeText={(t) => {
          setSection(t);
          clearError('section');
        }}
        invalid={errors.section}
        error="Enter your section."
        autoCapitalize="characters"
      />
      <SelectField
        label="Program"
        placeholder="Select program"
        value={program}
        options={programOptions}
        onChange={(v) => {
          setProgram(v);
          clearError('program');
        }}
        invalid={errors.program}
        error="Select your program."
      />
      <PasswordField
        label="Password"
        placeholder="At least 8 characters"
        value={password}
        onChangeText={(t) => {
          setPassword(t);
          clearError('password');
        }}
        invalid={errors.password}
        error="Password needs at least 8 characters."
      />

      <Pressable onPress={toggleReferral} style={styles.referralToggle} accessibilityState={{ expanded: referralOpen }}>
        <Animated.View style={chevronStyle}>
          <Svg width={14} height={14} viewBox="0 0 24 24" fill="none" stroke={colors.blueLight} strokeWidth={2.5}>
            <Path d="M6 9l6 6 6-6" strokeLinecap="round" strokeLinejoin="round" />
          </Svg>
        </Animated.View>
        <Text style={{ fontFamily: font.interBold, fontSize: fontSize.base, color: colors.blueLight }}>
          Have a referral code?
        </Text>
      </Pressable>
      <Animated.View style={[styles.referralClip, referralAnimStyle]}>
        <View onLayout={onReferralLayout} style={styles.referralInner}>
          <FormField
            label="Referral code (optional)"
            placeholder="e.g. JUAN2026"
            value={referral}
            onChangeText={setReferral}
            autoCapitalize="characters"
            autoCorrect={false}
          />
        </View>
      </Animated.View>

      <View style={{ marginTop: spacing.xs }}>
        <Button label="Create account" onPress={handleSubmit} />
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  referralToggle: { flexDirection: 'row', alignItems: 'center', gap: 6, alignSelf: 'flex-start', paddingVertical: 2 },
  referralClip: { overflow: 'hidden' },
  referralInner: { position: 'absolute', left: 0, right: 0, top: 0, paddingTop: 2 },
});
