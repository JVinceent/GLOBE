import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/fixtures/onboarding.dart';
import '../../state/auth_store.dart';
import '../../state/toast_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import 'form_field.dart';
import 'password_field.dart';
import 'select_field.dart';

/// Ports `#signupForm`, including the collapsible "Have a referral code?"
/// field, via acicstance-app's `app/screens/auth/SignUpForm.tsx`.
class SignUpForm extends StatefulWidget {
  const SignUpForm({super.key, required this.onSuccess, required this.onDuplicate});

  /// Called with the user's first name on a successful signup.
  final ValueChanged<String> onSuccess;

  /// Called when the SR Code already has a profile — the parent switches
  /// the active tab back to Log In.
  final VoidCallback onDuplicate;

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final _nameController = TextEditingController();
  final _srController = TextEditingController();
  final _sectionController = TextEditingController();
  final _passwordController = TextEditingController();
  final _referralController = TextEditingController();
  String _program = '';
  bool _referralOpen = false;

  bool _nameInvalid = false;
  bool _srInvalid = false;
  bool _sectionInvalid = false;
  bool _programInvalid = false;
  bool _passwordInvalid = false;

  @override
  void dispose() {
    _nameController.dispose();
    _srController.dispose();
    _sectionController.dispose();
    _passwordController.dispose();
    _referralController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    final trimmedName = _nameController.text.trim();
    final trimmedSr = _srController.text.trim();
    final trimmedSection = _sectionController.text.trim();

    setState(() {
      _nameInvalid = trimmedName.isEmpty;
      _srInvalid = trimmedSr.isEmpty;
      _sectionInvalid = trimmedSection.isEmpty;
      _programInvalid = _program.isEmpty;
      _passwordInvalid = _passwordController.text.length < 8;
    });
    if (_nameInvalid || _srInvalid || _sectionInvalid || _programInvalid || _passwordInvalid) return;

    final trimmedReferral = _referralController.text.trim();
    final authStore = context.read<AuthStore>();
    final result = authStore.signup(
      SignupInput(
        name: trimmedName,
        sr: trimmedSr,
        section: trimmedSection,
        program: _program,
        password: _passwordController.text,
        referral: trimmedReferral.isEmpty ? null : trimmedReferral,
      ),
    );

    if (!result.ok) {
      if (result.duplicate) {
        context.read<ToastStore>().show('That SR Code already has a profile — try Log In.', ToastType.error);
        widget.onDuplicate();
      }
      return;
    }

    context.read<ToastStore>().show(
          trimmedReferral.isNotEmpty ? 'Account created — referral applied!' : 'Account created.',
          ToastType.success,
        );
    widget.onSuccess(trimmedName.split(' ').first);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFormField(
          label: 'Full name',
          placeholder: 'Juan Dela Cruz',
          controller: _nameController,
          invalid: _nameInvalid,
          error: 'Enter your name.',
          textCapitalization: TextCapitalization.words,
          onChanged: (_) {
            if (_nameInvalid) setState(() => _nameInvalid = false);
          },
        ),
        SizedBox(height: AppSpacing.md),
        AppFormField(
          label: 'SR Code',
          placeholder: '21-00000',
          controller: _srController,
          invalid: _srInvalid,
          error: 'Enter a valid SR Code.',
          textCapitalization: TextCapitalization.characters,
          autocorrect: false,
          onChanged: (_) {
            if (_srInvalid) setState(() => _srInvalid = false);
          },
        ),
        SizedBox(height: AppSpacing.md),
        AppFormField(
          label: 'Section',
          placeholder: 'BSCS 3A',
          controller: _sectionController,
          invalid: _sectionInvalid,
          error: 'Enter your section.',
          textCapitalization: TextCapitalization.characters,
          onChanged: (_) {
            if (_sectionInvalid) setState(() => _sectionInvalid = false);
          },
        ),
        SizedBox(height: AppSpacing.md),
        SelectField(
          label: 'Program',
          placeholder: 'Select program',
          error: 'Select your program.',
          invalid: _programInvalid,
          value: _program,
          options: programOptions,
          onChanged: (v) => setState(() {
            _program = v;
            _programInvalid = false;
          }),
        ),
        SizedBox(height: AppSpacing.md),
        PasswordField(
          label: 'Password',
          placeholder: 'At least 8 characters',
          controller: _passwordController,
          invalid: _passwordInvalid,
          error: 'Password needs at least 8 characters.',
          onChanged: (_) {
            if (_passwordInvalid) setState(() => _passwordInvalid = false);
          },
        ),
        SizedBox(height: AppSpacing.md),
        GestureDetector(
          onTap: () => setState(() => _referralOpen = !_referralOpen),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedRotation(
                turns: _referralOpen ? 0.5 : 0,
                duration: const Duration(milliseconds: 200),
                child: Icon(Icons.keyboard_arrow_down, size: 14, color: colors.blueLight),
              ),
              const SizedBox(width: 6),
              Text(
                'Have a referral code?',
                style: AppFont.interBold(fontSize: AppFontSize.base, color: colors.blueLight),
              ),
            ],
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
          child: _referralOpen
              ? Padding(
                  padding: EdgeInsets.only(top: AppSpacing.md),
                  child: AppFormField(
                    label: 'Referral code (optional)',
                    placeholder: 'e.g. JUAN2026',
                    controller: _referralController,
                    textCapitalization: TextCapitalization.characters,
                    autocorrect: false,
                  ),
                )
              : const SizedBox(width: double.infinity, height: 0),
        ),
        SizedBox(height: AppSpacing.md + AppSpacing.xs),
        AppButton(label: 'Create account', onPressed: _handleSubmit),
      ],
    );
  }
}
