import 'dart:math';

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_dialog.dart';
import '../widgets/back_button.dart';
import '../widgets/screen.dart';
import 'auth/form_field.dart';
import 'auth/select_field.dart';

final _random = Random();

/// Maps a concern-type value to the CICS office it routes to. Ports
/// `concernOffices` (~line 2102 of INDEX.HTML) verbatim.
const Map<String, String> _concernTypes = {
  'service': 'A pantry service issue (printing, supplies, hygiene kits, tutoring, contests, WiFi)',
  'drrm': 'Disaster preparedness / emergency concern',
  'facility': 'Facility, safety, or accessibility concern',
  'other': 'Something else',
};

const Map<String, String> _concernOffices = {
  'service': 'the aCICStance Corner Coordinators',
  'drrm': 'the CICS DRRM Committee',
  'facility': 'the Office of Student Affairs',
  'other': 'the CICS Student Council',
};

/// Phase 16 — Feedback & Referral.
///
/// Ports INDEX.HTML's `#feedbackView` (~line 1284) end to end: the concern
/// type selector, the live routing hint (`fbRoutingText`, ~line 2112-2117 —
/// updates the instant a concern type is picked, before submit), the
/// description/contact fields, and submit (~line 2139-2151), via
/// acicstance-app's `app/screens/Feedback.tsx` — which itself stayed an
/// unbuilt placeholder through RN's own Phase 16, so this screen is sourced
/// directly from the HTML rather than ported from an existing RN
/// implementation. Front-end only: submit generates a random `FB-####`
/// reference for the local preview. There is no backend routing or ticket system.
///
/// Reached from two entry points (Profile's "Feedback & Referral" row, and
/// Category Detail's promo card) — both `context.push` this route, so a
/// plain pop always returns to whichever screen opened it, matching the
/// source's single `closeFeedback()` → Profile behavior for its only real
/// entry point while staying correct for the second one too.
class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _descController = TextEditingController();
  final _contactController = TextEditingController();
  String _concernType = '';
  bool _invalidType = false;
  bool _invalidDesc = false;

  @override
  void dispose() {
    _descController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final typeInvalid = _concernType.isEmpty;
    final descInvalid = _descController.text.trim().isEmpty;
    setState(() {
      _invalidType = typeInvalid;
      _invalidDesc = descInvalid;
    });
    if (typeInvalid || descInvalid) {
      await showAppMessage(
        context,
        title: 'Add your concern details',
        description: 'Select a concern type and enter a description before continuing.',
      );
      return;
    }

    final office = _concernOffices[_concernType]!;
    if (!await confirmAppAction(
      context,
      title: 'Create a feedback preview?',
      actionLabel: 'Create preview',
      description: 'This creates a reference on this device. Your concern won’t be sent to $office.',
    ) || !mounted) {
      return;
    }
    final ref = 'FB-${1000 + _random.nextInt(9000)}';
    await showAppMessage(
      context,
      title: 'Feedback preview created',
      actionLabel: 'Done',
      description: 'Reference $ref. The selected office is $office.',
    );
    if (mounted) widget.onBack();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    final office = _concernOffices[_concernType];
    final routingText = office != null
        ? 'This will be routed to $office.'
        : 'Pick a concern type to see which office this goes to.';

    return Screen(
      scroll: true,
      top: true,
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.md, bottom: AppSpacing.lg),
            child: Row(
              children: [
                AppBackButton(onPressed: widget.onBack, semanticLabel: 'Back to Profile'),
                const SizedBox(width: 12),
                Text('Feedback & Referral', style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary)),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  "Tell us what's going on. The CICS Student Council reviews every submission and forwards it to the office that can act on it — you'll see the routing before you send.",
                  style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary).copyWith(height: 1.55),
                ),
                SizedBox(height: AppSpacing.lg),
                SelectField(
                  label: 'What is this about?',
                  placeholder: 'Select a concern type',
                  error: 'Select a concern type.',
                  invalid: _invalidType,
                  value: _concernType.isEmpty ? '' : _concernTypes[_concernType]!,
                  options: _concernTypes.values.toList(),
                  onChanged: (label) {
                    final key = _concernTypes.entries.firstWhere((e) => e.value == label).key;
                    setState(() {
                      _concernType = key;
                      _invalidType = false;
                    });
                  },
                ),
                SizedBox(height: AppSpacing.md),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.surface2,
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.arrow_forward, size: 15, color: colors.textTertiary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          routingText,
                          style: AppFont.interMedium(fontSize: AppFontSize.sm, color: colors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: AppSpacing.md),
                AppFormField(
                  label: 'Describe your concern',
                  placeholder: 'What happened, and what would help?',
                  controller: _descController,
                  invalid: _invalidDesc,
                  error: 'Describe your concern.',
                  minLines: 5,
                  maxLines: 5,
                  onChanged: (_) {
                    if (_invalidDesc) setState(() => _invalidDesc = false);
                  },
                ),
                SizedBox(height: AppSpacing.md),
                AppFormField(
                  label: 'Your SR code or email (for follow-up, optional)',
                  placeholder: 'e.g. SR-24-01059',
                  controller: _contactController,
                ),
                SizedBox(height: AppSpacing.md + AppSpacing.xs),
                AppButton(label: 'Submit & forward to office', onPressed: _submit),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
