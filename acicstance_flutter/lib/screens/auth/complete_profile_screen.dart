import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../content/onboarding.dart';
import '../../content/privacy_notice.dart';
import '../../models/user.dart';
import '../../state/auth_store.dart';
import '../../state/toast_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/screen.dart';
import '../privacy_notice_screen.dart';
import 'form_field.dart';
import 'select_field.dart';

/// "Finish your profile" — once, after a student's first Google sign-in
/// (BACKEND.md §3.6). Google gives us the name and school email (the SR Code
/// comes from the email); this asks for section and program and records the
/// Privacy Notice consent with them (`complete_profile`).
///
/// Pops `true` when done, `false` if the student switched accounts instead.
class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key, required this.user});

  final User user;

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  late final _section = TextEditingController(text: widget.user.section ?? '');
  late String _program = widget.user.program ?? '';
  bool _sectionInvalid = false;
  bool _programInvalid = false;
  bool _busy = false;

  @override
  void dispose() {
    _section.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final section = _section.text.trim();
    setState(() {
      _sectionInvalid = section.isEmpty;
      _programInvalid = _program.isEmpty;
    });
    if (_sectionInvalid || _programInvalid) return;

    final auth = context.read<AuthStore>();
    final toasts = context.read<ToastStore>();
    setState(() => _busy = true);
    try {
      await auth.completeProfile(section: section, program: _program, consentVersion: privacyNoticeVersion);
      if (mounted) Navigator.of(context).pop(true);
    } on Object {
      if (!mounted) return;
      setState(() => _busy = false);
      toasts.show('Couldn’t save your profile — please try again.', ToastType.error);
    }
  }

  Future<void> _switchAccount() async {
    await context.read<AuthStore>().logout();
    if (mounted) Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final muted = AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary).copyWith(height: 1.4);
    return PopScope(
      canPop: false,
      child: Screen(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: AppSpacing.xxl),
            Text('Finish your profile', style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xxl, color: colors.textPrimary)),
            SizedBox(height: AppSpacing.sm),
            Text(
              'Hi ${widget.user.name.split(' ').first}! One last step${widget.user.sr == null ? '' : ' for ${widget.user.sr}'}.',
              style: muted,
            ),
            SizedBox(height: AppSpacing.xl),
            AppFormField(
              label: 'Section',
              placeholder: 'BSCS 3A',
              controller: _section,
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
            SizedBox(height: AppSpacing.lg),
            Wrap(
              children: [
                Text('By finishing, you agree to the ', style: muted),
                GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const PrivacyNoticeScreen()),
                  ),
                  child: Text(
                    'Privacy Notice',
                    style: AppFont.interBold(fontSize: AppFontSize.base, color: colors.blueLight)
                        .copyWith(decoration: TextDecoration.underline, decorationColor: colors.blueLight),
                  ),
                ),
                Text('.', style: muted),
              ],
            ),
            SizedBox(height: AppSpacing.lg),
            AppButton(label: 'Finish', loading: _busy, onPressed: _submit),
            SizedBox(height: AppSpacing.sm),
            AppButton(label: 'Use a different account', variant: AppButtonVariant.text, onPressed: _switchAccount),
          ],
        ),
      ),
    );
  }
}
