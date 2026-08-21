import React from 'react';
import { View } from 'react-native';
import { useNavigation } from '@react-navigation/native';
import type { CompositeNavigationProp } from '@react-navigation/native';
import type { BottomTabNavigationProp } from '@react-navigation/bottom-tabs';
import type { NativeStackNavigationProp } from '@react-navigation/native-stack';
import { useTheme } from '../theme';
import { Screen } from '../components/Screen';
import { SectionHeader } from '../components/SectionHeader';
import { Card } from '../components/Card';
import { ProfileRow } from '../components/ProfileRow';
import { Toggle } from '../components/Toggle';
import { showToast } from '../state/toastStore';
import { useAuthStore } from '../state/authStore';
import { useThemeStore } from '../state/themeStore';
import { userPoints } from '../data/fixtures/rewards';
import type { RootStackParamList, TabParamList } from '../navigation/types';
// Reveal is Phase 4's mount-entrance primitive, reused as-is (same
// cross-folder import pattern Phases 5/6 already established).
import { Reveal } from './home/Reveal';
import { ProfileHeader } from './profile/ProfileHeader';
import { ReferralBanner } from './profile/ReferralBanner';
import { ShortcutGrid } from './profile/ShortcutGrid';
import { PersonIcon, LinkedAccountsIcon, ChatIcon, MoonIcon, BellIcon, GlobeIcon, LogoutIcon } from './profile/icons';

type ProfileNavigationProp = CompositeNavigationProp<
  BottomTabNavigationProp<TabParamList, 'Profile'>,
  NativeStackNavigationProp<RootStackParamList>
>;

/**
 * Phase 7 — Profile, Settings, Theme & Feedback Entry.
 *
 * Ports INDEX.HTML's `#profileView` (~line 1198): the avatar/name/sub
 * identity block (`updateProfileView()`, ~line 2068 — driven live by
 * `currentUser`, same fixture-only auth as Phase 2), the referral promo, the
 * Rewards/Transactions shortcuts, the Personal Information/Support/Settings
 * row groups (dark-mode toggle wired to the real theme store; Push
 * notifications, Personal details, Linked accounts, and Language stay the
 * source's explicit stubs), and the Feedback & Referral ENTRY POINT only —
 * the form itself stays Phase 16's `FeedbackScreen` placeholder, per
 * Migration.md Phase 7's scope.
 */
export function ProfileScreen() {
  const { colors, spacing } = useTheme();
  const navigation = useNavigation<ProfileNavigationProp>();
  const currentUser = useAuthStore((s) => s.currentUser);
  const logout = useAuthStore((s) => s.logout);
  const mode = useThemeStore((s) => s.mode);
  const toggleTheme = useThemeStore((s) => s.toggle);

  // Mirrors `updateProfileView()` exactly, including its source quirk: a
  // null currentUser (shouldn't happen post-Auth, but the source doesn't
  // special-case it either) falls through to the same "Hello, Guest" display
  // as an actual guest session.
  const isStudent = !!currentUser && !currentUser.guest;
  const name = isStudent ? `Hello, ${currentUser!.name.trim().split(' ')[0]}` : 'Hello, Guest';
  const sub = isStudent ? `${currentUser!.sr} · ${currentUser!.program}` : 'Log in to save your points and history';
  const initial = isStudent ? currentUser!.name.trim().charAt(0).toUpperCase() : 'G';

  const stub = (label: string) => showToast(`${label} — this screen isn’t built yet.`);

  const handleLogout = () => {
    logout();
    showToast('Logged out.');
    navigation.getParent<NativeStackNavigationProp<RootStackParamList>>()?.replace('Auth');
  };

  return (
    <Screen scroll edges={['top']} contentStyle={{ paddingTop: spacing.sm, paddingBottom: 110 }}>
      <Reveal delay={0}>
        <ProfileHeader name={name} sub={sub} initial={initial} />
      </Reveal>

      <Reveal delay={70}>
        <ReferralBanner
          onPress={() => showToast('Referral link copied — earn 50 pts when a classmate signs up.', 'success')}
        />
      </Reveal>

      <Reveal delay={140}>
        <View style={{ marginHorizontal: spacing.xxl, marginBottom: 20 }}>
          <ShortcutGrid
            points={userPoints}
            onRewardsPress={() => navigation.navigate('Rewards')}
            onHistoryPress={() => navigation.navigate('Inbox')}
          />
        </View>
      </Reveal>

      <SectionHeader title="Personal Information" variant="small" />
      <Reveal delay={210}>
        <Card radius="md" style={{ marginHorizontal: spacing.xxl, marginBottom: 20, padding: 0, overflow: 'hidden' }}>
          <ProfileRow
            icon={<PersonIcon color={colors.blueLight} />}
            title="Personal details"
            subtitle="Name, section, program"
            onPress={() => stub('Personal details')}
          />
          <ProfileRow
            icon={<LinkedAccountsIcon color={colors.blueLight} />}
            title="Linked accounts"
            subtitle="Sync your accounts easily"
            onPress={() => stub('Linked accounts')}
            isLast
          />
        </Card>
      </Reveal>

      <SectionHeader title="Support" variant="small" />
      <Reveal delay={280}>
        <Card radius="md" style={{ marginHorizontal: spacing.xxl, marginBottom: 20, padding: 0, overflow: 'hidden' }}>
          <ProfileRow
            icon={<ChatIcon color={colors.blueLight} />}
            title="Feedback & Referral"
            subtitle="Report a concern to the right CICS office"
            onPress={() => navigation.navigate('Feedback')}
            isLast
          />
        </Card>
      </Reveal>

      <SectionHeader title="Settings" variant="small" />
      <Reveal delay={350}>
        <Card radius="md" style={{ marginHorizontal: spacing.xxl, marginBottom: 20, padding: 0, overflow: 'hidden' }}>
          <ProfileRow
            icon={<MoonIcon color={colors.blueLight} />}
            title="Dark mode"
            subtitle={`Using the ${mode === 'dark' ? 'dark' : 'light'} theme`}
            trailing={<Toggle value={mode === 'dark'} onValueChange={toggleTheme} accessibilityLabel="Toggle dark mode" />}
          />
          <ProfileRow
            icon={<BellIcon color={colors.blueLight} />}
            title="Push notifications"
            subtitle="Order & queue updates"
            trailing={<Toggle value disabled accessibilityLabel="Push notifications" />}
          />
          <ProfileRow
            icon={<GlobeIcon color={colors.blueLight} />}
            title="Language"
            subtitle="English (US)"
            onPress={() => stub('Language')}
          />
          <ProfileRow
            icon={<LogoutIcon color={colors.error} />}
            title="Log out"
            onPress={handleLogout}
            destructive
            // The source's #profileLogout button has no trailing chevron
            // (~line 1276-1279) — unlike every other actionable profile-row.
            trailing={null}
            isLast
          />
        </Card>
      </Reveal>
    </Screen>
  );
}
