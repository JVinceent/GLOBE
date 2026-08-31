import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

enum AuthTab { login, signup }

/// Ports `.auth-tabs`/`.tab-pill` (Log In / Sign Up toggle), via
/// acicstance-app's `app/screens/auth/AuthTabs.tsx`.
///
/// NOTE: INDEX.HTML has a real CSS bug here — `.auth-tabs` never declares
/// `position:relative`, so `.tab-pill` (`position:absolute`) sizes itself
/// against the wrong ancestor and renders as a giant vertical blob instead
/// of a small sliding indicator (verified against
/// acicstance-app/app/testing/references/auth.png). This implementation
/// intentionally does NOT reproduce that bug — the pill is correctly
/// constrained to this tab bar, which is the evidently-intended design given
/// the surrounding CSS (`width:calc(50% - 4px)`, `height:calc(100% - 8px)`
/// against a ~44px bar) — same call the RN port already made.
class AuthTabs extends StatelessWidget {
  const AuthTabs({super.key, required this.active, required this.onChanged});

  final AuthTab active;
  final ValueChanged<AuthTab> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;
    // Light mode's pill gradient reads better with white text; dark mode's
    // lighter cyan-to-blue pill reads better with near-black text — ports
    // the source's `body.light-mode .auth-tab.active{color:#fff}` override.
    final activeColor = colors.mode == ThemeMode2.dark ? const Color(0xFF04060B) : Colors.white;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        boxShadow: theme.shadows.card,
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOut,
            alignment: active == AuthTab.signup ? Alignment.centerRight : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [colors.blueLight, colors.blueMid],
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              _tab(AuthTab.login, 'Log In', activeColor, colors),
              _tab(AuthTab.signup, 'Sign Up', activeColor, colors),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tab(AuthTab tab, String label, Color activeColor, ThemeColors colors) {
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(tab),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppFont.interBold(
              fontSize: AppFontSize.base,
              color: active == tab ? activeColor : colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
