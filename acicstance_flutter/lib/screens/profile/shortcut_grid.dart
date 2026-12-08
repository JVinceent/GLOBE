import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../home/icons.dart' show StarIcon;
import 'icons.dart' show HistoryIcon;

class ShortcutGrid extends StatelessWidget {
  const ShortcutGrid({
    super.key,
    required this.onHistoryPressed,
    required this.onRewardsPressed,
    required this.onReferralsPressed,
  });

  final VoidCallback onHistoryPressed;
  final VoidCallback onRewardsPressed;
  final VoidCallback onReferralsPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final divider = VerticalDivider(width: 1, thickness: 1, indent: 20, endIndent: 20, color: colors.border);

    return AppCard(
      radius: AppCardRadius.lg,
      elevated: false,
      padding: EdgeInsets.zero,
      child: Material(
        type: MaterialType.transparency,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _ShortcutTile(
                  icon: HistoryIcon(color: colors.blueLight, size: 22),
                  title: 'Transactions',
                  onPressed: onHistoryPressed,
                ),
              ),
              divider,
              Expanded(
                child: _ShortcutTile(
                  icon: StarIcon(color: colors.blueLight, size: 22),
                  title: 'Rewards',
                  onPressed: onRewardsPressed,
                ),
              ),
              divider,
              Expanded(
                child: _ShortcutTile(
                  icon: Icon(Icons.people_outline, color: colors.blueLight, size: 24),
                  title: 'Referrals',
                  onPressed: onReferralsPressed,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile({required this.icon, required this.title, required this.onPressed});

  final Widget icon;
  final String title;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return Semantics(
      button: true,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.md),
          child: Column(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.blueLight.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: icon,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppFont.interBold(fontSize: AppFontSize.md, color: colors.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
