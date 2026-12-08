import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../content/onboarding.dart';
import '../../content/privacy_notice.dart';
import '../../models/user.dart';
import '../../state/auth_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ambient.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_dialog.dart';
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

    setState(() => _busy = true);
    try {
      if (!await confirmAppAction(
        context,
        title: 'Save your profile?',
        actionLabel: 'Save profile',
        description: 'Save your section and program to finish setting up your student account.',
      ) || !mounted) {
        return;
      }
      await context.read<AuthStore>().completeProfile(section: section, program: _program, consentVersion: privacyNoticeVersion);
      if (mounted) Navigator.of(context).pop(true);
    } on Object {
      if (!mounted) return;
      await showAppMessage(context, title: 'Couldn’t save your profile', description: 'Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _switchAccount() async {
    if (!await confirmAppAction(
      context,
      title: 'Switch accounts?',
      actionLabel: 'Log out',
      description: 'You’ll sign out and return to the login screen.',
    ) || !mounted) {
      return;
    }
    await context.read<AuthStore>().logout();
    if (mounted) Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final muted = AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary).copyWith(height: 1.4);
    // Same frame as AuthScreen: side gutter, vertically centred when it
    // fits, scrolls when the keyboard is up, and a readable max width on
    // tablets / the desk-PC web build.
    return PopScope(
      canPop: false,
      child: Screen(
        scroll: false,
        padding: EdgeInsets.zero,
        background: const Ambient(),
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Padding(padding: const EdgeInsets.only(top: 32, bottom: 22), child: _form(colors, muted)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _form(ThemeColors colors, TextStyle muted) {
    final user = widget.user;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: Image.asset('assets/brand/logo-mark.png', width: 52, height: 52, fit: BoxFit.contain)),
        const SizedBox(height: 14),
        Text(
          'Finish your profile',
          textAlign: TextAlign.center,
          style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xxl, color: colors.textPrimary),
        ),
        const SizedBox(height: 6),
        Text('One last step before you start.', textAlign: TextAlign.center, style: muted),
        SizedBox(height: AppSpacing.xxl),
        AppCard(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: colors.blueLight.withValues(alpha: 0.14),
                child: Text(
                  user.name.trim().isEmpty ? '?' : user.name.trim()[0].toUpperCase(),
                  style: AppFont.poppinsBold(fontSize: AppFontSize.lg, color: colors.blueLight),
                ),
              ),
              SizedBox(width: AppSpacing.md + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFont.interBold(fontSize: AppFontSize.md, color: colors.textPrimary),
                    ),
                    if (user.sr case final sr?)
                      Text(
                        'SR Code $sr',
                        style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textTertiary),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.xl),
        AppFormField(
          label: 'Section',
          placeholder: 'BSCS 1101',
          controller: _section,
          invalid: _sectionInvalid,
          error: 'Enter your section.',
          textCapitalization: TextCapitalization.characters,
          onChanged: (_) {
            if (_sectionInvalid) setState(() => _sectionInvalid = false);
          },
        ),
        SizedBox(height: AppSpacing.lg),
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
        SizedBox(height: AppSpacing.xl),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            Text('By finishing, you agree to the ', style: muted),
            GestureDetector(
              onTap: () =>
                  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PrivacyNoticeScreen())),
              child: Text(
                'Privacy Notice',
                style: AppFont.interBold(
                  fontSize: AppFontSize.base,
                  color: colors.blueLight,
                ).copyWith(decoration: TextDecoration.underline, decorationColor: colors.blueLight),
              ),
            ),
            Text('.', style: muted),
          ],
        ),
        SizedBox(height: AppSpacing.md),
        AppButton(label: 'Finish', loading: _busy, onPressed: _submit),
        SizedBox(height: AppSpacing.sm),
        AppButton(label: 'Use a different account', variant: AppButtonVariant.text, onPressed: _switchAccount),
      ],
    );
  }
}
