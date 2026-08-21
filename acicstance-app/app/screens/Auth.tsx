import React, { useState } from 'react';
import { Image, KeyboardAvoidingView, Platform, ScrollView, StyleSheet, Text, View } from 'react-native';
import { useNavigation } from '@react-navigation/native';
import type { NativeStackNavigationProp } from '@react-navigation/native-stack';
import { SafeAreaView } from 'react-native-safe-area-context';
import Animated, { FadeInDown, useReducedMotion } from 'react-native-reanimated';
import { useTheme } from '../theme';
import { useAuthStore } from '../state/authStore';
import { showToast } from '../state/toastStore';
import { Button } from '../components/Button';
import { AuthTab, AuthTabs } from './auth/AuthTabs';
import { LoginForm } from './auth/LoginForm';
import { SignUpForm } from './auth/SignUpForm';
import type { RootStackParamList } from '../navigation/types';

const BRAND_LOGO = require('../assets/brand/logo-mark.png');

/**
 * Phase 2 — Authentication.
 *
 * Ports INDEX.HTML's Auth view (`#authView`, ~line 941): Log In / Sign Up
 * tabs, Guest mode, and the post-auth hand-off to Onboarding. This is local
 * fixture authentication only (Migration.md Phase 2) — `authStore` is an
 * in-memory, unpersisted registry that starts empty every launch, exactly
 * like the source's `studentProfiles = {}`. It is NOT a real auth system and
 * must not be mistaken for one.
 */
export function AuthScreen() {
  const { colors, spacing, font, fontSize } = useTheme();
  const navigation = useNavigation<NativeStackNavigationProp<RootStackParamList, 'Auth'>>();
  const continueAsGuest = useAuthStore((s) => s.continueAsGuest);
  const reducedMotion = useReducedMotion();
  const [tab, setTab] = useState<AuthTab>('login');

  // Ports `enterOnboarding()`: a short delay after the success toast (so it's
  // readable) before handing off — 900ms normally, 100ms under reduced motion,
  // matching the source exactly. One-way transition, same as Splash -> Auth.
  const goToOnboarding = () => {
    setTimeout(() => navigation.replace('Onboarding'), reducedMotion ? 100 : 900);
  };

  const handleGuest = () => {
    continueAsGuest();
    showToast('Continuing as guest.');
    goToOnboarding();
  };

  return (
    <SafeAreaView edges={['top', 'bottom']} style={[styles.flex, { backgroundColor: colors.bg }]}>
      <KeyboardAvoidingView behavior={Platform.OS === 'ios' ? 'padding' : undefined} style={styles.flex}>
        <ScrollView
          contentContainerStyle={[styles.content, { paddingHorizontal: spacing.xxl }]}
          keyboardShouldPersistTaps="handled"
          showsVerticalScrollIndicator={false}
        >
          <View style={styles.brandBlock}>
            <Image source={BRAND_LOGO} style={styles.brandLogo} resizeMode="contain" />
            <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.xxl, color: colors.textPrimary }}>
              aCICStance Corner
            </Text>
            <Text
              style={{
                fontFamily: font.interBold,
                fontSize: fontSize.sm,
                color: colors.textTertiary,
                textTransform: 'uppercase',
                letterSpacing: 1.5,
                marginTop: 4,
              }}
            >
              CICS Student Council
            </Text>
          </View>

          <View style={{ marginBottom: spacing.xl }}>
            <AuthTabs active={tab} onChange={setTab} />
          </View>

          <Animated.View key={tab} entering={reducedMotion ? undefined : FadeInDown.duration(300).springify().damping(18)}>
            {tab === 'login' ? (
              <LoginForm onSuccess={goToOnboarding} />
            ) : (
              <SignUpForm onSuccess={goToOnboarding} onDuplicate={() => setTab('login')} />
            )}
          </Animated.View>

          <View style={[styles.divider, { marginTop: spacing.xl }]}>
            <View style={[styles.dividerLine, { backgroundColor: colors.border }]} />
            <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.sm, color: colors.textTertiary }}>or</Text>
            <View style={[styles.dividerLine, { backgroundColor: colors.border }]} />
          </View>

          <View style={{ marginTop: spacing.md }}>
            <Button label="Continue as Guest" variant="secondary" onPress={handleGuest} />
          </View>
          <Text
            style={{
              fontFamily: font.interRegular,
              fontSize: fontSize.sm,
              color: colors.textTertiary,
              textAlign: 'center',
              marginTop: spacing.sm,
              lineHeight: fontSize.sm * 1.35,
            }}
          >
            You can browse services as a guest — signing in later saves your points and history.
          </Text>
        </ScrollView>
      </KeyboardAvoidingView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  flex: { flex: 1 },
  content: { flexGrow: 1, justifyContent: 'center', paddingTop: 32, paddingBottom: 22 },
  brandBlock: { alignItems: 'center', paddingVertical: 10, marginBottom: 16 },
  brandLogo: { width: 52, height: 52, marginBottom: 10 },
  divider: { flexDirection: 'row', alignItems: 'center', gap: 10 },
  dividerLine: { flex: 1, height: 1 },
});
