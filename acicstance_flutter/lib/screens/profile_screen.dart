import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/fixtures/rewards.dart' as rewards_fixture;
import '../state/auth_store.dart';
import '../state/theme_store.dart';
import '../state/toast_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/app_toggle.dart';
import '../widgets/profile_row.dart';
import '../widgets/screen.dart';
import '../widgets/section_header.dart';
import 'home/reveal.dart';
import 'profile/icons.dart';
import 'profile/profile_header.dart';
import 'profile/referral_banner.dart';
import 'profile/shortcut_grid.dart';

/// Phase 7 — Profile, Settings, Theme & Feedback Entry.
///
/// Ports INDEX.HTML's `#profileView` (~line 1198): the avatar/name/sub
/// identity block (`updateProfileView()`, ~line 2068 — driven live by
/// `currentUser`, same fixture-only auth as Phase 2), the referral promo,
/// the Rewards/Transactions shortcuts, the Personal Information/Support/
/// Settings row groups (dark-mode toggle wired to the real [ThemeStore];
/// Push notifications, Personal details, Linked accounts, and Language stay
/// the source's explicit stubs), and the Feedback & Referral ENTRY POINT
/// only — the form itself stays Phase 16's `FeedbackScreen` placeholder, per
/// Migration.md Phase 7's scope. Ported from acicstance-app's
/// `app/screens/Profile.tsx`.
///
/// [Reveal] is Phase 4's mount-entrance primitive (screens/home/reveal.dart)
/// — reused as-is rather than duplicated, per Migration.md's "don't
/// duplicate shared components" rule.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.onGoToRewards,
    required this.onGoToInbox,
    required this.onGoToFeedback,
    required this.onLoggedOut,
    this.onOpenPrintQueue,
    this.onOpenItemRequests,
  });

  final VoidCallback onGoToRewards;
  final VoidCallback onGoToInbox;
  final VoidCallback onGoToFeedback;

  /// Called after [AuthStore.logout] — the caller replaces the stack back to
  /// Auth, mirroring the source's `navigation.replace('Auth')`.
  final VoidCallback onLoggedOut;

  /// Officers only: the print desk (B3). The row is hidden for everyone else.
  final VoidCallback? onOpenPrintQueue;

  /// Officers only: the item desk (B4).
  final VoidCallback? onOpenItemRequests;

  @override
  Widget build(BuildContext context) {
    final authStore = context.watch<AuthStore>();
    final themeStore = context.watch<ThemeStore>();
    final colors = AppTheme.of(context).colors;

    // Mirrors `updateProfileView()` exactly, including its source quirk: a
    // null currentUser (shouldn't happen post-Auth, but the source doesn't
    // special-case it either) falls through to the same "Hello, Guest"
    // display as an actual guest session.
    final currentUser = authStore.currentUser;
    final isStudent = currentUser != null && !currentUser.guest;
    final name = isStudent ? 'Hello, ${currentUser.name.trim().split(' ').first}' : 'Hello, Guest';
    final sub = isStudent ? '${currentUser.sr} · ${currentUser.program}' : 'Log in to save your points and history';
    final initial = isStudent ? currentUser.name.trim().substring(0, 1).toUpperCase() : 'G';

    void stub(String label) => context.read<ToastStore>().show('$label — this screen isn’t built yet.');

    void handleLogout() {
      context.read<AuthStore>().logout();
      context.read<ToastStore>().show('Logged out.');
      onLoggedOut();
    }

    return Screen(
      scroll: true,
      bottom: false,
      padding: EdgeInsets.only(top: AppSpacing.sm, bottom: 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Reveal(child: ProfileHeader(name: name, sub: sub, initial: initial)),
          Reveal(
            delay: 70,
            child: ReferralBanner(
              onPressed: () => context
                  .read<ToastStore>()
                  .show('Referral link copied — earn 50 pts when a classmate signs up.', ToastType.success),
            ),
          ),
          Reveal(
            delay: 140,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(bottom: 20),
              child: ShortcutGrid(
                points: rewards_fixture.userPoints,
                onRewardsPressed: onGoToRewards,
                onHistoryPressed: onGoToInbox,
              ),
            ),
          ),
          const SectionHeader(title: 'Personal Information', variant: SectionHeaderVariant.small),
          Reveal(
            delay: 210,
            child: AppCard(
              margin: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(bottom: 20),
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ProfileRow(
                    icon: PersonIcon(color: colors.blueLight),
                    title: 'Personal details',
                    subtitle: 'Name, section, program',
                    onPressed: () => stub('Personal details'),
                  ),
                  ProfileRow(
                    icon: LinkedAccountsIcon(color: colors.blueLight),
                    title: 'Linked accounts',
                    subtitle: 'Sync your accounts easily',
                    onPressed: () => stub('Linked accounts'),
                    isLast: true,
                  ),
                ],
              ),
            ),
          ),
          if ((currentUser?.isOfficer ?? false) && onOpenPrintQueue != null) ...[
            const SectionHeader(title: 'Officer', variant: SectionHeaderVariant.small),
            Reveal(
              delay: 245,
              child: AppCard(
                margin: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(bottom: 20),
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ProfileRow(
                      icon: Icon(Icons.print_outlined, size: 20, color: colors.blueLight),
                      title: 'Print queue',
                      subtitle: 'Open files and move jobs along',
                      onPressed: onOpenPrintQueue,
                      isLast: onOpenItemRequests == null,
                    ),
                    if (onOpenItemRequests != null)
                      ProfileRow(
                        icon: Icon(Icons.inventory_2_outlined, size: 20, color: colors.blueLight),
                        title: 'Item requests',
                        subtitle: 'Hand out supplies and take back loans',
                        onPressed: onOpenItemRequests,
                        isLast: true,
                      ),
                  ],
                ),
              ),
            ),
          ],
          const SectionHeader(title: 'Support', variant: SectionHeaderVariant.small),
          Reveal(
            delay: 280,
            child: AppCard(
              margin: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(bottom: 20),
              padding: EdgeInsets.zero,
              child: ProfileRow(
                icon: ChatIcon(color: colors.blueLight),
                title: 'Feedback & Referral',
                subtitle: 'Report a concern to the right CICS office',
                onPressed: onGoToFeedback,
                isLast: true,
              ),
            ),
          ),
          const SectionHeader(title: 'Settings', variant: SectionHeaderVariant.small),
          Reveal(
            delay: 350,
            child: AppCard(
              margin: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(bottom: 20),
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ProfileRow(
                    icon: MoonIcon(color: colors.blueLight),
                    title: 'Dark mode',
                    subtitle: 'Using the ${themeStore.mode == ThemeMode2.dark ? 'dark' : 'light'} theme',
                    trailing: AppToggle(
                      value: themeStore.mode == ThemeMode2.dark,
                      onChanged: (_) => themeStore.toggle(),
                      semanticLabel: 'Toggle dark mode',
                    ),
                  ),
                  ProfileRow(
                    icon: BellIcon(color: colors.blueLight),
                    title: 'Push notifications',
                    subtitle: 'Order & queue updates',
                    trailing: const AppToggle(value: true, disabled: true, semanticLabel: 'Push notifications'),
                  ),
                  ProfileRow(
                    icon: GlobeIcon(color: colors.blueLight),
                    title: 'Language',
                    subtitle: 'English (US)',
                    onPressed: () => stub('Language'),
                  ),
                  ProfileRow(
                    icon: LogoutIcon(color: colors.error),
                    title: 'Log out',
                    onPressed: handleLogout,
                    destructive: true,
                    // The source's #profileLogout button has no trailing
                    // chevron (~line 1276-1279) — unlike every other
                    // actionable profile row.
                    trailing: const SizedBox.shrink(),
                    isLast: true,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
