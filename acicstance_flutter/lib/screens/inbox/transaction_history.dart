import 'package:flutter/material.dart';
import '../../models/queue.dart';
import '../../models/request.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';

/// Ports `.tx-history` + `renderTx()`/the `#txToggle` handler (~line 3024),
/// via acicstance-app's `app/screens/inbox/TransactionHistory.tsx`. "View
/// all" reveals `moreItems` with a max-height expand + fade-in; the toggle
/// label swaps to "Show less " (source's own trailing space, kept verbatim)
/// and its chevron rotates 180deg.
class TransactionHistory extends StatefulWidget {
  const TransactionHistory({super.key, required this.defaultItems, required this.moreItems});

  final List<Transaction> defaultItems;
  final List<Transaction> moreItems;

  @override
  State<TransactionHistory> createState() => _TransactionHistoryState();
}

class _TransactionHistoryState extends State<TransactionHistory> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;
    final isEmpty = widget.defaultItems.isEmpty && widget.moreItems.isEmpty;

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
                  'Transaction History',
                  style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl - 3, color: colors.textPrimary),
                ),
                if (widget.moreItems.isNotEmpty)
                  GestureDetector(
                    onTap: () => setState(() => _expanded = !_expanded),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _expanded ? 'Show less ' : 'View all ',
                          style: AppFont.interBold(fontSize: AppFontSize.sm, color: colors.blueLight),
                        ),
                        AnimatedRotation(
                          turns: _expanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 250),
                          child: Icon(Icons.keyboard_arrow_down, size: 16, color: colors.blueLight),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: const EmptyState(
                title: 'No transactions yet',
                subtitle: 'Completed and queued requests will show up here.',
              ),
            )
          else ...[
            Column(
              children: [
                for (var i = 0; i < widget.defaultItems.length; i++)
                  _TxRow(
                    tx: widget.defaultItems[i],
                    isLast: i == widget.defaultItems.length - 1 && widget.moreItems.isEmpty,
                  ),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              child: !_expanded
                  ? const SizedBox(width: double.infinity, height: 0)
                  : Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Column(
                        children: [
                          for (var i = 0; i < widget.moreItems.length; i++)
                            _TxRow(tx: widget.moreItems[i], isLast: i == widget.moreItems.length - 1),
                        ],
                      ),
                    ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Status dot+label color, ~line 543. `pending` is a fixed amber (#fbbf24)
/// in the source — NOT the theme's `--warning` token — so it's hardcoded
/// here too rather than mapped to `colors.warning`.
Color _statusColor(RequestStatus status, ThemeColors colors) {
  switch (status) {
    case RequestStatus.completed:
      return colors.success;
    case RequestStatus.queue:
      return colors.blueLight;
    case RequestStatus.pending:
      return const Color(0xFFFBBF24);
  }
}

class _TxRow extends StatelessWidget {
  const _TxRow({required this.tx, required this.isLast});

  final Transaction tx;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final parts = tx.date.split(' ');
    final month = parts.isNotEmpty ? parts[0] : '';
    final day = parts.length > 1 ? parts[1] : '';
    final color = _statusColor(tx.status, colors);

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
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                    const SizedBox(width: 5),
                    Text(tx.label, style: AppFont.interBold(fontSize: AppFontSize.sm, color: color)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
