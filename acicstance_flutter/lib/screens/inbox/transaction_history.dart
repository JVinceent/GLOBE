import 'package:flutter/material.dart';
import '../../models/queue.dart';
import '../../models/request.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import 'transaction_row.dart';

/// The Activity screen's inline "Activity History" card. Deliberately
/// shows only resolved activity (Completed/Cancelled) — Pending/In Queue
/// items are still visible elsewhere (the Active Request card at the top
/// of Activity, and My Requests' Request Status/In Progress screens), so
/// surfacing them again here would be noise, not signal. "View All"
/// navigates to a dedicated full-history screen (with an All/Completed/
/// Cancelled filter) rather than expanding in place.
class TransactionHistory extends StatelessWidget {
  const TransactionHistory({super.key, required this.items, required this.onViewAll, this.previewCount = 3});

  final List<Transaction> items;
  final VoidCallback onViewAll;
  final int previewCount;

  static const _resolvedStatuses = {RequestStatus.completed, RequestStatus.cancelled};

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;
    final resolved = items.where((t) => _resolvedStatuses.contains(t.status)).toList();
    final preview = resolved.take(previewCount).toList();

    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(bottom: AppSpacing.lg),
      padding: EdgeInsets.all(AppSpacing.xl).copyWith(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        boxShadow: theme.shadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.only(bottom: AppSpacing.lg),
            margin: const EdgeInsets.only(bottom: 2),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: colors.border))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Activity History',
                  style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl - 3, color: colors.textPrimary),
                ),
                if (resolved.isNotEmpty)
                  GestureDetector(
                    onTap: onViewAll,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('View All ', style: AppFont.interBold(fontSize: AppFontSize.sm, color: colors.blueLight)),
                        Icon(Icons.arrow_forward, size: 14, color: colors.blueLight),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (preview.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: const EmptyState(
                title: 'No completed or cancelled activity yet',
                subtitle: 'Finished and cancelled requests will show up here.',
              ),
            )
          else
            Column(
              children: [
                for (var i = 0; i < preview.length; i++)
                  TransactionRow(tx: preview[i], isLast: i == preview.length - 1),
              ],
            ),
        ],
      ),
    );
  }
}