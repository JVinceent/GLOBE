import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/auth_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_dialog.dart';
import 'auth_messages.dart';
import 'form_field.dart';
import 'password_field.dart';

/// Ports `#loginForm`, via acicstance-app's `app/screens/auth/LoginForm.tsx`.
class LoginForm extends StatefulWidget {
  const LoginForm({super.key, required this.onSuccess});

  /// Called with the user's first name on a successful login.
  final ValueChanged<String> onSuccess;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _srController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _invalidSr = false;
  bool _invalidPw = false;
  bool _busy = false;

  @override
  void dispose() {
    _srController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (_busy) return;
    final trimmedSr = _srController.text.trim();
    final srInvalid = trimmedSr.isEmpty;
    final pwInvalid = _passwordController.text.isEmpty;
    setState(() {
      _invalidSr = srInvalid;
      _invalidPw = pwInvalid;
    });
    if (srInvalid || pwInvalid) return;

    setState(() => _busy = true);
    try {
      if (!await confirmAppAction(
        context,
        title: 'Log in?',
        actionLabel: 'Log in',
        description: 'Sign in to access your requests, points, and activity.',
      ) || !mounted) {
        return;
      }
      final result = await context.read<AuthStore>().login(trimmedSr, _passwordController.text);
      if (!mounted) return;
      if (!result.ok) {
        await showAuthFailure(context, result.failure!);
        return;
      }
      final firstName = result.user!.name.trim().split(' ').first;
      await showAppMessage(
        context,
        title: 'Welcome back, $firstName',
        description: 'You’re signed in to aCICStance.',
        actionLabel: 'Continue',
      );
      if (mounted) widget.onSuccess(firstName);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFormField(
          label: 'SR Code',
          placeholder: '21-00000',
          controller: _srController,
          invalid: _invalidSr,
          error: 'Enter your SR Code.',
          textCapitalization: TextCapitalization.characters,
          autocorrect: false,
          onChanged: (_) {
            if (_invalidSr) setState(() => _invalidSr = false);
          },
        ),
        SizedBox(height: AppSpacing.md),
        PasswordField(
          label: 'Password',
          placeholder: '••••••••',
          controller: _passwordController,
          invalid: _invalidPw,
          error: 'Enter your password.',
          onChanged: (_) {
            if (_invalidPw) setState(() => _invalidPw = false);
          },
        ),
        Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showAppMessage(
              context,
              title: 'Reset your password',
              // There is no email reset yet; Google with the same school
              // address reaches the same account (BACKEND.md §3.6).
              description: context.read<AuthStore>().supportsGoogle
                  ? 'Use Continue with Google with your school account. It signs in to the same account.'
                  : 'Ask a CICS officer at the booth to reset it for you.',
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Text(
                'Forgot password?',
                style: AppFont.poppinsMedium(fontSize: 12, color: colors.link),
              ),
            ),
          ),
        ),
        SizedBox(height: AppSpacing.xs),
        AppButton(label: 'Log In', loading: _busy, onPressed: _handleSubmit),
      ],
    );
  }
}
