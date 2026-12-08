import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/auth_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/back_button.dart';
import '../widgets/profile_row.dart';
import '../widgets/screen.dart';

/// Profile → Linked accounts: which sign-in methods this account has. Supabase
/// links Google by itself on the first Google sign-in with the same school
/// email, so there is nothing to connect from here.
class LinkedAccountsScreen extends StatelessWidget {
  const LinkedAccountsScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthStore>();
    final user = auth.currentUser;
    final colors = AppTheme.of(context).colors;
    final noteStyle = AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textSecondary);
    final providers = user?.providers ?? const <String>[];
    final email = user?.email;

    Widget method(IconData icon, String title, bool linked, {bool isLast = false}) => ProfileRow(
      icon: Icon(icon, size: 20, color: colors.blueLight),
      title: title,
      subtitle: linked ? 'Connected' : 'Not connected',
      trailing: linked ? Icon(Icons.check_circle, size: 20, color: colors.success) : const SizedBox.shrink(),
      isLast: isLast,
      compact: true,
    );

    return Screen(
      scroll: true,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Row(
            children: [
              AppBackButton(onPressed: onBack, semanticLabel: 'Back to Profile'),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  'Linked accounts',
                  style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary),
                ),
              ),
            ],
          ),
          if (email != null) Text('Signed in as $email', style: noteStyle),
          AppCard(
            radius: AppCardRadius.lg,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                method(Icons.badge_outlined, 'SR Code and password', providers.contains('email')),
                method(Icons.account_circle_outlined, 'Google', providers.contains('google'), isLast: true),
              ],
            ),
          ),
          if (!providers.contains('google') && auth.supportsGoogle)
            Text(
              'To connect Google, log out, then choose Continue with Google using your school email.',
              style: noteStyle,
            ),
        ],
      ),
    );
  }
}
