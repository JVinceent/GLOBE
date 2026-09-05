import 'package:flutter/material.dart';
import '../../models/queue.dart';
import '../../theme/app_theme.dart';

/// A single date+name+id / points+status row, shared by the Activity
/// screen's inline "Activity History" card and the dedicated full history
/// screen it now pushes to.
class TransactionRow extends StatelessWidget {
  const TransactionRow({super.key, required this.tx, required this.isLast});

  final Transaction tx;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final parts = tx.date.split(' ');
    final month = parts.isNotEmpty ? parts[0] : '';
    final day = parts.length > 1 ? parts[1] : '';

    return Container(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
      decoration: BoxDecoration(
        border: isLast ? null : Border(bottom: BorderSide(color: colors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 38,
            child: Column(
              children: [
                Text(
                  month.toUpperCase(),
                  style: AppFont.interBold(fontSize: 9.5, color: colors.textTertiary),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Text(day, style: AppFont.poppinsExtraBold(fontSize: AppFontSize.lg, color: colors.textPrimary)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(tx.name, style: AppFont.interBold(fontSize: AppFontSize.md, color: colors.textPrimary)),
                Text(tx.id, style: AppFont.interSemiBold(fontSize: 10.5, color: colors.textTertiary)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(tx.pts, style: AppFont.interBold(fontSize: AppFontSize.sm, color: colors.textSecondary)),
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(
                  tx.label,
                  style: AppFont.interSemiBold(fontSize: AppFontSize.sm, color: colors.textTertiary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}