import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../content/onboarding.dart';
import '../../content/privacy_notice.dart';
import '../privacy_notice_screen.dart';
import '../../state/auth_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_dialog.dart';
import 'auth_messages.dart';
import 'form_field.dart';
import 'password_field.dart';
import 'select_field.dart';

/// Ports `#signupForm`, including the collapsible "Have a referral code?"
/// field, via acicstance-app's `app/screens/auth/SignUpForm.tsx`.
class SignUpForm extends StatefulWidget {
  const SignUpForm({super.key, required this.onSuccess, required this.onDuplicate, this.initialReferralCode});

  /// Called with the user's first name on a successful signup.
  final ValueChanged<String> onSuccess;

  /// Called when the SR Code already has a profile — the parent switches
  /// the active tab back to Log In.
  final VoidCallback onDuplicate;
  final String? initialReferralCode;

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final _nameController = TextEditingController();
  final _srController = TextEditingController();
  final _sectionController = TextEditingController();
  final _passwordController = TextEditingController();
  late final _referralController = TextEditingController(text: widget.initialReferralCode);
  String _program = '';
  late bool _referralOpen = widget.initialReferralCode != null;

  bool _nameInvalid = false;
  bool _srInvalid = false;
  bool _sectionInvalid = false;
  bool _programInvalid = false;
  bool _passwordInvalid = false;
  bool _busy = false;
  bool _consented = false;
  bool _consentInvalid = false;

  @override
  void dispose() {
    _nameController.dispose();
    _srController.dispose();
    _sectionController.dispose();
    _passwordController.dispose();
    _referralController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (_busy) return;
    final trimmedName = _nameController.text.trim();
    final trimmedSr = _srController.text.trim();
    final trimmedSection = _sectionController.text.trim();

    setState(() {
      _nameInvalid = trimmedName.isEmpty;
      _srInvalid = trimmedSr.isEmpty;
      _sectionInvalid = trimmedSection.isEmpty;
      _programInvalid = _program.isEmpty;
      _passwordInvalid = _passwordController.text.length < 8;
      _consentInvalid = !_consented;
    });
    if (_nameInvalid || _srInvalid || _sectionInvalid || _programInvalid || _passwordInvalid) return;
    if (!_consented) {
      await showAuthFailure(context, AuthFailure.consentRequired);
      return;
    }

    final trimmedReferral = _referralController.text.trim();
    final input = SignupInput(
      name: trimmedName,
      sr: trimmedSr,
      section: trimmedSection,
      program: _program,
      password: _passwordController.text,
      referral: trimmedReferral.isEmpty ? null : trimmedReferral,
      privacyConsentVersion: privacyNoticeVersion,
    );
    setState(() => _busy = true);
    try {
      if (!await confirmAppAction(
        context,
        title: 'Create your account?',
        actionLabel: 'Create account',
        description: 'We’ll use these details for your aCICStance student profile.',
      ) || !mounted) {
        return;
      }
      final result = await context.read<AuthStore>().signup(input);
      if (!mounted) return;
      if (!result.ok) {
        final failure = result.failure!;
        final returnToLogin = failure == AuthFailure.duplicateAccount || failure == AuthFailure.emailNotConfirmed;
        await showAuthFailure(context, failure, actionLabel: returnToLogin ? 'Go to log in' : 'Dismiss');
        if (mounted && returnToLogin) {
          widget.onDuplicate();
        }
        return;
      }
      await showAppMessage(
        context,
        title: 'Account created',
        actionLabel: 'Continue',
        description: 'Your student account is ready to use.',
      );
      if (mounted) widget.onSuccess(trimmedName.split(' ').first);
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
          label: 'Full name',
          placeholder: 'Juan A. Dela Cruz',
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
          placeholder: 'BSCS 1101',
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
          anchored: true,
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
                child: Icon(Icons.keyboard_arrow_down, size: 14, color: colors.link),
              ),
              const SizedBox(width: 6),
              Text(
                'Have a referral code?',
                style: AppFont.interBold(fontSize: AppFontSize.base, color: colors.link),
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
        SizedBox(height: AppSpacing.md),
        _ConsentRow(
          checked: _consented,
          invalid: _consentInvalid,
          onChanged: (v) => setState(() {
            _consented = v;
            _consentInvalid = false;
          }),
          onOpenNotice: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const PrivacyNoticeScreen()),
          ),
        ),
        SizedBox(height: AppSpacing.md + AppSpacing.xs),
        AppButton(label: 'Create account', loading: _busy, onPressed: _handleSubmit),
      ],
    );
  }
}

/// "I agree to the Privacy Notice" — required before Create account.
class _ConsentRow extends StatelessWidget {
  const _ConsentRow({required this.checked, required this.invalid, required this.onChanged, required this.onOpenNotice});

  final bool checked;
  final bool invalid;
  final ValueChanged<bool> onChanged;
  final VoidCallback onOpenNotice;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final boxColor = checked ? colors.blueLight : (invalid ? colors.error : colors.border);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Semantics(
          checked: checked,
          label: 'I agree to the Privacy Notice',
          child: GestureDetector(
            onTap: () => onChanged(!checked),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: checked ? colors.blueLight : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: boxColor, width: 1.6),
              ),
              child: checked ? const Icon(Icons.check, size: 15, color: Colors.white) : null,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Wrap(
            children: [
              GestureDetector(
                onTap: () => onChanged(!checked),
                child: Text('I agree to the ', style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary)),
              ),
              GestureDetector(
                onTap: onOpenNotice,
                child: Text(
                  'Privacy Notice',
                  style: AppFont.interBold(fontSize: AppFontSize.base, color: colors.link)
                      .copyWith(decoration: TextDecoration.underline, decorationColor: colors.link),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
