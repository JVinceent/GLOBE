import 'package:flutter/material.dart';

import '../../data/repositories/referrals_repository.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_dialog.dart';

class ReferralActivity extends StatefulWidget {
  const ReferralActivity({super.key, required this.overview});

  final ReferralOverview overview;

  @override
  State<ReferralActivity> createState() => _ReferralActivityState();
}

class _ReferralActivityState extends State<ReferralActivity> {
  static const _previewCount = 3;
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final overview = widget.overview;
    final entries = _showAll ? overview.entries : overview.entries.take(_previewCount);
    final detailStyle = AppFont.poppinsRegular(fontSize: AppFontSize.sm, color: colors.textSecondary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        AppCard(
          radius: AppCardRadius.lg,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.md),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 3,
                  child: _Stat(icon: Icons.group_outlined, label: 'Invited', value: '${overview.invited}'),
                ),
                VerticalDivider(width: 1, color: colors.border),
                Expanded(
                  flex: 3,
                  child: _Stat(icon: Icons.how_to_reg_outlined, label: 'Joined', value: '${overview.joined}'),
                ),
                VerticalDivider(width: 1, color: colors.border),
                Expanded(
                  flex: 4,
                  child: _Stat(
                    icon: Icons.paid_outlined,
                    label: 'Points earned',
                    value: '${overview.pointsEarned} pts',
                  ),
                ),
              ],
            ),
          ),
        ),
        AppCard(
          radius: AppCardRadius.lg,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                child: Row(
                  children: [
                    Icon(Icons.schedule, color: colors.blueLight),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Recent Referrals',
                        style: AppFont.poppinsBold(fontSize: AppFontSize.lg, color: colors.textPrimary),
                      ),
                    ),
                    if (overview.entries.length > _previewCount)
                      TextButton(
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => setState(() => _showAll = !_showAll),
                        child: Text(_showAll ? 'Show Less' : 'View All'),
                      ),
                  ],
                ),
              ),
              if (overview.entries.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.md),
                  child: Column(
                    spacing: AppSpacing.xs,
                    children: [
                      Image.asset('assets/mascot/helphie-reading.png', height: 110, excludeFromSemantics: true),
                      Text(
                        'No referrals yet',
                        style: AppFont.poppinsBold(fontSize: AppFontSize.md, color: colors.textPrimary),
                      ),
                      Text(
                        'Classmates who sign up with your code will appear here.',
                        textAlign: TextAlign.center,
                        style: detailStyle,
                      ),
                    ],
                  ),
                )
              else
                // Material so the row ripple paints above the card surface.
                Material(
                  type: MaterialType.transparency,
                  child: Column(
                    children: [
                      for (final (index, entry) in entries.indexed) ...[
                        if (index > 0)
                          Divider(height: 1, indent: AppSpacing.lg, endIndent: AppSpacing.lg, color: colors.border),
                        _ReferralRow(entry: entry),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: colors.blueLight, size: 22),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: AppFont.poppinsMedium(fontSize: AppFontSize.sm, color: colors.textSecondary),
                ),
                Text(
                  value,
                  style: AppFont.poppinsBold(fontSize: AppFontSize.lg, color: colors.textPrimary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReferralRow extends StatelessWidget {
  const _ReferralRow({required this.entry});

  final ReferralEntry entry;

  void _showStatus(BuildContext context) {
    showAppMessage(
      context,
      title: entry.completed ? 'Referral completed' : 'Referral pending',
      description: entry.completed
          ? 'This referral was verified and its points were added to your account.'
          : 'This classmate used your referral code. No points have been awarded for this referral.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final statusColor = entry.completed ? colors.success : colors.blueLight;
    final date = MaterialLocalizations.of(context).formatShortDate(entry.createdAt.toLocal());

    return InkWell(
      onTap: () => _showStatus(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: colors.blueLight.withValues(alpha: 0.10),
              child: Icon(Icons.mail_outline, size: 20, color: colors.blueLight),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.maskedEmail ?? 'Classmate',
                    style: AppFont.poppinsSemiBold(fontSize: AppFontSize.base, color: colors.textPrimary),
                  ),
                  Text(
                    date,
                    style: AppFont.poppinsRegular(fontSize: AppFontSize.sm, color: colors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            DecoratedBox(
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.xs,
                  children: [
                    Icon(entry.completed ? Icons.check : Icons.schedule, size: 14, color: statusColor),
                    Text(
                      entry.completed ? 'Completed' : 'Pending',
                      style: AppFont.poppinsSemiBold(fontSize: AppFontSize.sm, color: statusColor),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Icon(Icons.chevron_right, size: 20, color: colors.textTertiary),
          ],
        ),
      ),
    );
  }
}
