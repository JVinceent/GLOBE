import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../content/onboarding.dart';
import '../state/auth_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_dialog.dart';
import '../widgets/back_button.dart';
import '../widgets/screen.dart';
import 'auth/form_field.dart';
import 'auth/select_field.dart';

/// Profile → Personal details. Only reachable by signed-in students.
class PersonalDetailsScreen extends StatefulWidget {
  const PersonalDetailsScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<PersonalDetailsScreen> createState() => _PersonalDetailsScreenState();
}

class _PersonalDetailsScreenState extends State<PersonalDetailsScreen> {
  late final _user = context.read<AuthStore>().currentUser;
  late final _name = TextEditingController(text: _user?.name);
  late final _section = TextEditingController(text: _user?.section);
  late String _program = _user?.program ?? '';
  bool _nameInvalid = false;
  bool _sectionInvalid = false;
  bool _programInvalid = false;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _section.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    final name = _name.text.trim();
    final section = _section.text.trim();
    // Same limits as the `profiles` table checks.
    setState(() {
      _nameInvalid = name.isEmpty || name.length > 120;
      _sectionInvalid = section.isEmpty || section.length > 40;
      _programInvalid = _program.isEmpty;
    });
    if (_nameInvalid || _sectionInvalid || _programInvalid) return;

    setState(() => _busy = true);
    try {
      if (!await confirmAppAction(
            context,
            title: 'Save changes?',
            actionLabel: 'Save',
            description: 'Your profile will be updated with these details.',
          ) ||
          !mounted) {
        return;
      }
      try {
        await context.read<AuthStore>().updateProfile(name: name, section: section, program: _program);
      } on Object {
        if (mounted) {
          await showAppMessage(
            context,
            title: 'Couldn’t save your details',
            description: 'Check your connection and try again.',
          );
        }
        return;
      }
      if (!mounted) return;
      await showAppMessage(
        context,
        title: 'Details saved',
        description: 'Your profile is up to date.',
        actionLabel: 'Done',
      );
      if (mounted) widget.onBack();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final sr = _user?.sr;

    return Screen(
      scroll: true,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Row(
            children: [
              AppBackButton(onPressed: widget.onBack, semanticLabel: 'Back to Profile'),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  'Personal details',
                  style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary),
                ),
              ),
            ],
          ),
          AppFormField(
            label: 'Full name',
            controller: _name,
            invalid: _nameInvalid,
            error: 'Enter your name (up to 120 characters).',
            textCapitalization: TextCapitalization.words,
          ),
          AppFormField(
            label: 'Section',
            controller: _section,
            invalid: _sectionInvalid,
            error: 'Enter your section (up to 40 characters).',
            textCapitalization: TextCapitalization.characters,
          ),
          SelectField(
            label: 'Program',
            placeholder: 'Select program',
            error: 'Select your program.',
            invalid: _programInvalid,
            value: _program,
            options: programOptions,
            anchored: true,
            onChanged: (value) => setState(() {
              _program = value;
              _programInvalid = false;
            }),
          ),
          if (sr != null)
            Text(
              'SR Code: $sr. This can’t be changed here.',
              style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textSecondary),
            ),
          AppButton(label: 'Save changes', onPressed: _save),
        ],
      ),
    );
  }
}
