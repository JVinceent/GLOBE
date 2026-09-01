import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../home/icons.dart' show ChevronRightIcon;
import '../profile/icons.dart' show ChatIcon;

/// Ports `.inv-link-row` (~line 3362 of INDEX.HTML) — the "Feedback &
/// Referral Mechanism" category's `kind: links` rows, via acicstance-app's
/// `app/screens/inventory/LinkRow.tsx`. Always uses the chat icon
/// regardless of the specific link, matching the source exactly (it's
/// hardcoded in the row template, not looked up per-link).
class LinkRow extends StatelessWidget {
  const LinkRow({super.key, required this.link, required this.onPressed});

  final InventoryLink link;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.md),
        onTap: onPressed,
        child: Container(
          padding: EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadii.md),
            boxShadow: theme.shadows.card,
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.blueLight.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ChatIcon(color: colors.blueLight, size: 17),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      link.label,
                      style: AppFont.interBold(fontSize: AppFontSize.md, color: colors.textPrimary),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      link.sub,
                      style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textSecondary),
                    ),
                  ],
                ),
              ),
              ChevronRightIcon(color: colors.textTertiary, size: 15),
            ],
          ),
        ),
      ),
    );
  }
}
