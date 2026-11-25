import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/auth_store.dart';
import '../../state/toast_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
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

    final authStore = context.read<AuthStore>();
    final toastStore = context.read<ToastStore>();
    setState(() => _busy = true);
    final result = await authStore.login(trimmedSr, _passwordController.text);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!result.ok) {
      toastStore.show(authFailureMessage(result.failure!), ToastType.error);
      return;
    }
    final firstName = result.user!.name.trim().split(' ').first;
    toastStore.show('Welcome back, $firstName.', ToastType.success);
    widget.onSuccess(firstName);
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
        SizedBox(height: AppSpacing.md + AppSpacing.xs),
        AppButton(label: 'Log In', loading: _busy, onPressed: _handleSubmit),
        SizedBox(height: AppSpacing.md),
        Center(
          child: GestureDetector(
            onTap: () => context
                .read<ToastStore>()
                .show('Ask a CICS officer at the booth to reset it for you.'),
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                'Forgot password?',
                style: AppFont.interMedium(fontSize: AppFontSize.sm, color: colors.textTertiary),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
