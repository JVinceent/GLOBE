import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/auth_store.dart';
import '../state/theme_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/app_dialog.dart';
import '../widgets/app_toggle.dart';
import '../widgets/profile_row.dart';
import '../widgets/screen.dart';
import '../widgets/section_header.dart';
import 'home/reveal.dart';
import 'profile/icons.dart';
import 'profile/profile_header.dart';
import 'profile/shortcut_grid.dart';

/// Profile identity, account shortcuts, support and settings.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.onGoToRewards,
    required this.onGoToInbox,
    required this.onGoToFeedback,
    required this.onGoToReferrals,
    required this.onGoToPersonalDetails,
    required this.onGoToLinkedAccounts,
    required this.onLoggedOut,
    this.onOpenOfficerConsole,
  });

  final VoidCallback onGoToRewards;
  final VoidCallback onGoToInbox;
  final VoidCallback onGoToFeedback;
  final VoidCallback onGoToReferrals;
  final VoidCallback onGoToPersonalDetails;
  final VoidCallback onGoToLinkedAccounts;

  /// Called after [AuthStore.logout] — the caller replaces the stack back to
  /// Auth, mirroring the source's `navigation.replace('Auth')`.
  final VoidCallback onLoggedOut;

  /// Officers only: the officer console (B5 — print queue, item requests,
  /// stock, slots, roles). The row is hidden for everyone else.
  final VoidCallback? onOpenOfficerConsole;

  @override
  Widget build(BuildContext context) {
    final authStore = context.watch<AuthStore>();
    final themeStore = context.watch<ThemeStore>();
    final colors = AppTheme.of(context).colors;

    final currentUser = authStore.currentUser;
    final student = currentUser?.guest == false ? currentUser : null;
    final name = student == null ? 'Guest' : _nonEmpty(student.name) ?? 'Student';
    const cardMargin = EdgeInsets.symmetric(horizontal: AppSpacing.xl);
    const sectionPadding = EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.xl, AppSpacing.xxl, AppSpacing.sm);

    /// Account pages need an account: guests are offered the login screen.
    Future<void> openAccountPage(VoidCallback open) async {
      if (student != null) return open();
      if (!await confirmAppAction(
        context,
        title: 'Log in to continue',
        actionLabel: 'Log in',
        description: 'Account details are only available to signed-in students.',
      ) || !context.mounted) {
        return;
      }
      await authStore.logout();
      if (context.mounted) onLoggedOut();
    }

    Future<void> handleLogout() async {
      if (!await confirmAppAction(
        context,
        title: 'Log out?',
        actionLabel: 'Log out',
        description: 'You’ll return to the login screen.',
      ) || !context.mounted) {
        return;
      }
      await authStore.logout();
      if (!context.mounted) return;
      await showAppMessage(context, title: 'Logged out', description: 'You can sign in again at any time.', actionLabel: 'Done');
      if (context.mounted) onLoggedOut();
    }

    return Screen(
      scroll: true,
      bottom: false,
      padding: const EdgeInsets.only(bottom: 110),
      background: ColoredBox(color: Color.alphaBlend(colors.blueLight.withValues(alpha: 0.025), colors.bg)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Reveal(
            child: ProfileHeader(
              name: name,
              isGuest: student == null,
              srCode: _nonEmpty(student?.sr),
              section: _nonEmpty(student?.section),
              avatarUrl: student?.avatarUrl,
              photoKey: student == null ? null : (student.id ?? student.sr ?? 'local'),
            ),
          ),
          Reveal(
            delay: 70,
            child: Padding(
              padding: cardMargin,
              child: ShortcutGrid(
                onRewardsPressed: onGoToRewards,
                onHistoryPressed: onGoToInbox,
                onReferralsPressed: onGoToReferrals,
              ),
            ),
          ),
          const SectionHeader(title: 'Personal Information', variant: SectionHeaderVariant.small, padding: sectionPadding),
          Reveal(
            delay: 140,
            child: AppCard(
              radius: AppCardRadius.lg,
              elevated: false,
              margin: cardMargin,
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ProfileRow(
                    icon: PersonIcon(color: colors.blueLight),
                    title: 'Personal details',
                    subtitle: 'Name, section, program',
                    onPressed: () => openAccountPage(onGoToPersonalDetails),
                    compact: true,
                  ),
                  ProfileRow(
                    icon: LinkedAccountsIcon(color: colors.blueLight),
                    title: 'Linked accounts',
                    subtitle: 'How you sign in',
                    onPressed: () => openAccountPage(onGoToLinkedAccounts),
                    compact: true,
                    isLast: true,
                  ),
                ],
              ),
            ),
          ),
          if ((currentUser?.isOfficer ?? false) && onOpenOfficerConsole != null) ...[
            const SectionHeader(title: 'Officer', variant: SectionHeaderVariant.small, padding: sectionPadding),
            Reveal(
              delay: 180,
              child: AppCard(
                radius: AppCardRadius.lg,
                elevated: false,
                margin: cardMargin,
                padding: EdgeInsets.zero,
                child: ProfileRow(
                  icon: Icon(Icons.admin_panel_settings_outlined, size: 20, color: colors.blueLight),
                  title: 'Officer console',
                  subtitle: 'Queues, stock, slots and roles',
                  onPressed: onOpenOfficerConsole,
                  compact: true,
                  isLast: true,
                ),
              ),
            ),
          ],
          const SectionHeader(title: 'Support', variant: SectionHeaderVariant.small, padding: sectionPadding),
          Reveal(
            delay: 210,
            child: AppCard(
              radius: AppCardRadius.lg,
              elevated: false,
              margin: cardMargin,
              padding: EdgeInsets.zero,
              child: ProfileRow(
                icon: ChatIcon(color: colors.blueLight),
                title: 'Feedback & Referral',
                subtitle: 'Report a concern to the right CICS office',
                onPressed: onGoToFeedback,
                compact: true,
                isLast: true,
              ),
            ),
          ),
          const SectionHeader(title: 'Settings', variant: SectionHeaderVariant.small, padding: sectionPadding),
          Reveal(
            delay: 280,
            child: AppCard(
              radius: AppCardRadius.lg,
              elevated: false,
              margin: cardMargin,
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ProfileRow(
                    icon: MoonIcon(color: colors.blueLight),
                    title: 'Dark mode',
                    subtitle: 'Using the ${themeStore.mode == ThemeMode2.dark ? 'dark' : 'light'} theme',
                    compact: true,
                    trailing: AppToggle(
                      value: themeStore.mode == ThemeMode2.dark,
                      onChanged: (_) => themeStore.toggle(),
                      semanticLabel: 'Toggle dark mode',
                    ),
                  ),
                  ProfileRow(
                    icon: BellIcon(color: colors.blueLight),
                    title: 'Push notifications',
                    subtitle: 'Not available yet',
                    compact: true,
                    // Needs FCM (BACKEND.md B7), so it must not look switched on.
                    onPressed: () => showUnavailableFeature(context, 'Push notifications'),
                    trailing: const AppToggle(value: false, disabled: true, semanticLabel: 'Push notifications'),
                  ),
                  ProfileRow(
                    icon: LogoutIcon(color: colors.error),
                    title: 'Log out',
                    onPressed: handleLogout,
                    destructive: true,
                    compact: true,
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

String? _nonEmpty(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
