import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_dialog.dart';
import '../widgets/back_button.dart';
import '../widgets/screen.dart';
import 'auth/form_field.dart';

const _ratingLabels = ['Poor', 'Fair', 'Good', 'Very good', 'Excellent'];

/// Rate a completed service: 1–5 stars plus an optional comment. Front-end
/// only for now: submitting confirms locally and nothing is sent (there is no
/// ratings table until a BACKEND.md phase adds one), same as Feedback.
class RateServiceScreen extends StatefulWidget {
  const RateServiceScreen({super.key, required this.item, required this.onBack});

  final ToRateItem item;
  final VoidCallback onBack;

  @override
  State<RateServiceScreen> createState() => _RateServiceScreenState();
}

class _RateServiceScreenState extends State<RateServiceScreen> {
  final _commentController = TextEditingController();
  int _rating = 0;
  bool _invalid = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_rating == 0) {
      setState(() => _invalid = true);
      await showAppMessage(
        context,
        title: 'Pick a rating',
        description: 'Tap a star to rate this service before submitting.',
      );
      return;
    }
    final name = widget.item.serviceName;
    if (!await confirmAppAction(
          context,
          title: 'Submit your rating?',
          actionLabel: 'Submit',
          description: 'You’re rating $name $_rating out of 5. It won’t be sent anywhere yet.',
        ) ||
        !mounted) {
      return;
    }
    await showAppMessage(
      context,
      title: 'Thanks for your feedback',
      actionLabel: 'Done',
      description: 'Your ${_ratingLabels[_rating - 1].toLowerCase()} rating of $name was noted.',
    );
    if (mounted) widget.onBack();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final item = widget.item;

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
                AppBackButton(onPressed: widget.onBack, semanticLabel: 'Back to To Rate'),
                const SizedBox(width: 12),
                Text('Rate service', style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary)),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    boxShadow: AppTheme.of(context).shadows.card,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.serviceName, style: AppFont.interBold(fontSize: AppFontSize.md, color: colors.textPrimary)),
                      const SizedBox(height: 2),
                      Text(
                        '${item.txnId} · Completed ${item.completedDate}',
                        style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textSecondary),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: AppSpacing.lg),
                Text('How was it?', style: AppFont.poppinsExtraBold(fontSize: AppFontSize.lg, color: colors.textPrimary)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 1; i <= 5; i++)
                      Semantics(
                        button: true,
                        label: '$i star${i == 1 ? '' : 's'}',
                        selected: _rating == i,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => setState(() {
                            _rating = i;
                            _invalid = false;
                          }),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Icon(
                              i <= _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                              size: 44,
                              color: i <= _rating
                                  ? const Color(0xFFFFB400)
                                  : (_invalid ? colors.emergency : colors.textTertiary),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _rating == 0 ? 'Tap a star to rate' : _ratingLabels[_rating - 1],
                  textAlign: TextAlign.center,
                  style: AppFont.interMedium(fontSize: AppFontSize.base, color: colors.textSecondary),
                ),
                SizedBox(height: AppSpacing.lg),
                AppFormField(
                  label: 'Comments (optional)',
                  placeholder: 'Tell us what went well or what could be better',
                  controller: _commentController,
                  minLines: 4,
                  maxLines: 4,
                ),
                SizedBox(height: AppSpacing.md + AppSpacing.xs),
                AppButton(label: 'Submit rating', onPressed: _submit),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
