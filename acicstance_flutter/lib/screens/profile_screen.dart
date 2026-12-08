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
    required this.onLoggedOut,
    this.onOpenOfficerConsole,
  });

  final VoidCallback onGoToRewards;
  final VoidCallback onGoToInbox;
  final VoidCallback onGoToFeedback;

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

    void stub(String label) => showUnavailableFeature(context, label);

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
            ),
          ),
          Reveal(
            delay: 70,
            child: Padding(
              padding: cardMargin,
              child: ShortcutGrid(
                onRewardsPressed: onGoToRewards,
                onHistoryPressed: onGoToInbox,
                onReferralsPressed: () => showAppMessage(
                  context,
                  title: 'Referral link',
                  description: 'Sharing a referral link from this screen isn’t available yet.',
                ),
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
                    onPressed: () => stub('Personal details'),
                    compact: true,
                  ),
                  ProfileRow(
                    icon: LinkedAccountsIcon(color: colors.blueLight),
                    title: 'Linked accounts',
                    subtitle: 'Sync your accounts easily',
                    onPressed: () => stub('Linked accounts'),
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
                    subtitle: 'Order & queue updates',
                    compact: true,
                    trailing: const AppToggle(value: true, disabled: true, semanticLabel: 'Push notifications'),
                  ),
                  ProfileRow(
                    icon: GlobeIcon(color: colors.blueLight),
                    title: 'Language',
                    subtitle: 'English (US)',
                    onPressed: () => stub('Language'),
                    compact: true,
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
