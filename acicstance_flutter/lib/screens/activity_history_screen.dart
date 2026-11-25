import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import 'inbox/transaction_row.dart';
import '../theme/app_theme.dart';
import '../widgets/back_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/screen.dart';
import '../data/repositories/request_repository.dart';
import '../widgets/load_builder.dart';

enum _HistoryFilter { all, completed, cancelled }

/// Activity -> "View All": the full transaction history, reached from the
/// Activity screen's "Activity History" card instead of expanding it in
/// place. Filterable by All / Completed / Cancelled — "All" is the only
/// place Pending/In Queue transactions are visible in this history (the
/// inline card on Activity deliberately hides them).
class ActivityHistoryScreen extends StatefulWidget {
  const ActivityHistoryScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<ActivityHistoryScreen> createState() => _ActivityHistoryScreenState();
}

class _ActivityHistoryScreenState extends State<ActivityHistoryScreen> {
  _HistoryFilter _filter = _HistoryFilter.all;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return Screen(
      scroll: true,
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.md, bottom: AppSpacing.lg),
            child: Row(
              children: [
                AppBackButton(onPressed: widget.onBack, semanticLabel: 'Back to Activity'),
                const SizedBox(width: 12),
                Text('Activity History', style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary)),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(bottom: AppSpacing.lg),
            child: Row(
              children: [
                _FilterChip(
                  label: 'All',
                  selected: _filter == _HistoryFilter.all,
                  onTap: () => setState(() => _filter = _HistoryFilter.all),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Completed',
                  selected: _filter == _HistoryFilter.completed,
                  onTap: () => setState(() => _filter = _HistoryFilter.completed),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Cancelled',
                  selected: _filter == _HistoryFilter.cancelled,
                  onTap: () => setState(() => _filter = _HistoryFilter.cancelled),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: LoadBuilder<List<Transaction>>(
              load: context.read<RequestRepository>().history,
              builder: (context, all) {
                final items = switch (_filter) {
                  _HistoryFilter.all => all,
                  _HistoryFilter.completed => all.where((t) => t.status == RequestStatus.completed).toList(),
                  _HistoryFilter.cancelled => all.where((t) => t.status == RequestStatus.cancelled).toList(),
                };
                return items.isEmpty
                ? EmptyState(
                    title: switch (_filter) {
                      _HistoryFilter.all => 'No activity yet',
                      _HistoryFilter.completed => 'No completed activity yet',
                      _HistoryFilter.cancelled => 'No cancelled activity yet',
                    },
                    subtitle: 'Requests will show up here as they move through the queue.',
                  )
                : Container(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      boxShadow: AppTheme.of(context).shadows.card,
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < items.length; i++)
                          TransactionRow(tx: items[i], isLast: i == items.length - 1),
                      ],
                    ),
                  );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? colors.blueLight : colors.surface2,
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
        child: Text(
          label,
          style: AppFont.interBold(fontSize: AppFontSize.sm, color: selected ? Colors.white : colors.textSecondary),
        ),
      ),
    );
  }
}