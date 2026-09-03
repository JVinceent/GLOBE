import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/auth_store.dart';
import '../state/toast_store.dart';
import '../theme/app_theme.dart';
import '../widgets/ambient.dart';
import '../widgets/app_button.dart';
import '../widgets/screen.dart';
import 'auth/auth_tabs.dart';
import 'auth/login_form.dart';
import 'auth/signup_form.dart';
 
/// Phase 2 — Authentication.
///
/// Ports INDEX.HTML's Auth view (`#authView`, ~line 941): Log In / Sign Up
/// tabs, Guest mode, and the post-auth hand-off to Onboarding, via
/// acicstance-app's `app/screens/Auth.tsx`. This is local fixture
/// authentication only (Migration.md Phase 2) — [AuthStore] is an in-memory,
/// unpersisted registry that starts empty every launch, exactly like the
/// source's `studentProfiles = {}`. It is NOT a real auth system and must
/// not be mistaken for one.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.onDone});
 
  /// Called once auth (or guest) succeeds and the hand-off delay elapses —
  /// the caller navigates to Onboarding.
  final VoidCallback onDone;
 
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}
 
class _AuthScreenState extends State<AuthScreen> {
  AuthTab _tab = AuthTab.login;
 
  // Ports `enterOnboarding()`: a short delay after the success toast (so
  // it's readable) before handing off — 900ms normally, matching the
  // source. One-way transition, same as Splash -> Auth.
  void _goToOnboarding(String _) {
    final reducedMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    Future.delayed(Duration(milliseconds: reducedMotion ? 100 : 900), () {
      if (mounted) widget.onDone();
    });
  }
 
  void _handleGuest() {
    context.read<AuthStore>().continueAsGuest();
    context.read<ToastStore>().show('Continuing as guest.');
    _goToOnboarding('Guest');
  }
 
  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
 
    // Own scroll handling (Screen's scroll:true just pins content to the
    // top and leaves dead space below whenever content is shorter than the
    // viewport). Centering inside a min-height-constrained ConstrainedBox
    // keeps normal scrolling when content overflows, but fills and centers
    // the card vertically when it doesn't — matching the target layout.
    return Screen(
      scroll: false,
      padding: EdgeInsets.zero,
      background: const Ambient(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: _buildContent(colors),
              ),
            ),
          );
        },
      ),
    );
  }
 
  Widget _buildContent(ThemeColors colors) {
    return Padding(
      padding: const EdgeInsets.only(top: 32, bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              children: [
                Image.asset('assets/brand/logo-mark.png', width: 52, height: 52, fit: BoxFit.contain),
                const SizedBox(height: 10),
                Text(
                  'aCICStance Corner',
                  style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xxl, color: colors.textPrimary),
                ),
                const SizedBox(height: 4),
                Text(
                  'CICS STUDENT COUNCIL',
                  style: AppFont.interBold(fontSize: AppFontSize.sm, color: colors.textTertiary)
                      .copyWith(letterSpacing: 1.5),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.xl),
            child: AuthTabs(active: _tab, onChanged: (t) => setState(() => _tab = t)),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(animation),
                child: child,
              ),
            ),
            child: _tab == AuthTab.login
                ? LoginForm(key: const ValueKey('login'), onSuccess: _goToOnboarding)
                : SignUpForm(
                    key: const ValueKey('signup'),
                    onSuccess: _goToOnboarding,
                    onDuplicate: () => setState(() => _tab = AuthTab.login),
                  ),
          ),
          Padding(
            padding: EdgeInsets.only(top: AppSpacing.xl),
            child: Row(
              children: [
                Expanded(child: Divider(color: colors.border, height: 1)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text('or', style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textTertiary)),
                ),
                Expanded(child: Divider(color: colors.border, height: 1)),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: AppSpacing.md),
            child: AppButton(label: 'Continue as Guest', variant: AppButtonVariant.secondary, onPressed: _handleGuest),
          ),
          Padding(
            padding: EdgeInsets.only(top: AppSpacing.sm),
            child: Text(
              'You can browse services as a guest — signing in later saves your points and history.',
              textAlign: TextAlign.center,
              style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textTertiary)
                  .copyWith(height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}