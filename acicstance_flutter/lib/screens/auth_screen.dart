import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../state/auth_store.dart';
import '../theme/app_theme.dart';
import '../widgets/ambient.dart';
import '../widgets/app_button.dart';
import '../widgets/app_dialog.dart';
import '../widgets/screen.dart';
import 'auth/auth_messages.dart';
import 'auth/auth_tabs.dart';
import 'auth/complete_profile_screen.dart';
import 'auth/google_button.dart';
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
  const AuthScreen({super.key, required this.onDone, this.referralCode});
 
  /// Called when authentication or guest confirmation is complete.
  final VoidCallback onDone;
  final String? referralCode;
 
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}
 
class _AuthScreenState extends State<AuthScreen> {
  late AuthTab _tab = widget.referralCode == null ? AuthTab.login : AuthTab.signup;
  bool _googleBusy = false;

  @override
  void initState() {
    super.initState();
    // Back from a Google sign-in that never finished its profile step (app
    // closed, or the web redirect) — resume that step.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final user = context.read<AuthStore>().currentUser;
      if (user != null && user.needsProfile) _finishGoogle(user);
    });
  }

  @override
  void didUpdateWidget(covariant AuthScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.referralCode != null && widget.referralCode != oldWidget.referralCode) {
      _tab = AuthTab.signup;
    }
  }

  Future<void> _handleGoogle() async {
    if (_googleBusy) return;
    setState(() => _googleBusy = true);
    try {
      if (!await confirmAppAction(
        context,
        title: 'Continue with Google?',
        actionLabel: 'Continue',
        description: 'Use your BatStateU school account to sign in.',
      ) || !mounted) {
        return;
      }
      final result = await context.read<AuthStore>().continueWithGoogle();
      if (!mounted) return;
      if (!result.ok) {
        if (result.failure != AuthFailure.canceled) await showAuthFailure(context, result.failure!);
        return;
      }
      await _finishGoogle(result.user!);
    } finally {
      if (mounted) setState(() => _googleBusy = false);
    }
  }

  Future<void> _finishGoogle(User user) async {
    if (user.needsProfile) {
      final done = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => CompleteProfileScreen(user: user)),
      );
      if (done != true || !mounted) return;
    }
    final firstName = user.name.trim().split(' ').first;
    await showAppMessage(
      context,
      title: 'Welcome, $firstName',
      description: 'You’re signed in to aCICStance.',
      actionLabel: 'Continue',
    );
    if (mounted) widget.onDone();
  }

  void _goToOnboarding(String _) => widget.onDone();
 
  Future<void> _handleGuest() async {
    final confirmed = await confirmAppAction(
      context,
      title: 'Continue as guest?',
      actionLabel: 'Continue',
      description: 'You can still sign in later to save your points and activity.',
    );
    if (!confirmed || !mounted) return;
    context.read<AuthStore>().continueAsGuest();
    widget.onDone();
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
          if (context.read<AuthStore>().supportsGoogle) ...[
            GoogleButton(onPressed: _handleGoogle, loading: _googleBusy),
            Padding(
              padding: EdgeInsets.only(top: AppSpacing.sm),
              child: Text(
                'Use your @g.batstate-u.edu.ph account. New here? Continuing means you agree to the Privacy Notice.',
                textAlign: TextAlign.center,
                style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textTertiary).copyWith(height: 1.35),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Row(
                children: [
                  Expanded(child: Divider(color: colors.border, height: 1)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      'or use your SR Code',
                      style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textTertiary),
                    ),
                  ),
                  Expanded(child: Divider(color: colors.border, height: 1)),
                ],
              ),
            ),
          ],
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
                    key: ValueKey(('signup', widget.referralCode)),
                    initialReferralCode: widget.referralCode,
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
