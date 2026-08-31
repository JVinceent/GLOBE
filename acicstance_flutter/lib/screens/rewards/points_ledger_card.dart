import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';

/// Ports `#ledgerCard` ("Points ledger", ~line 1192 of INDEX.HTML) —
/// [entries] rendered as a flat list, most-recent first (fixture order is
/// already the source's `history` array order — do not re-sort), via
/// acicstance-app's `app/screens/rewards/PointsLedgerCard.tsx`. Note the
/// negative-delta color is `--text-secondary` in the source (~line 608),
/// NOT an error/red tone — kept exactly, not remapped to `colors.error`.
class PointsLedgerCard extends StatelessWidget {
  const PointsLedgerCard({super.key, required this.entries});

  final List<PointsHistoryEntry> entries;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(bottom: AppSpacing.lg),
      padding: EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: theme.colors.surface,
        borderRadius: BorderRadius.circular(AppRadii.md),
        boxShadow: theme.shadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Points ledger',
            style: AppFont.poppinsExtraBold(fontSize: AppFontSize.md + 2, color: theme.colors.textPrimary),
          ),
          const SizedBox(height: 14),
          for (final (i, entry) in entries.indexed)
            Container(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
              decoration: i < entries.length - 1
                  ? BoxDecoration(border: Border(bottom: BorderSide(color: theme.colors.border)))
                  : null,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          entry.name,
                          style: AppFont.interBold(fontSize: AppFontSize.base, color: theme.colors.textPrimary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          entry.sub,
                          style: AppFont.interRegular(fontSize: AppFontSize.sm, color: theme.colors.textTertiary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${entry.delta} pts',
                    style: AppFont.interBold(
                      fontSize: AppFontSize.base,
                      color: entry.positive ? theme.colors.success : theme.colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
