import 'package:flutter/material.dart';
import '../../data/fixtures/my_requests.dart' as my_requests_fixture;
import '../../models/my_requests.dart';
import '../../models/status.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/back_button.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/screen.dart';
import '../../widgets/status_pill.dart';

/// My Requests -> In Progress: additional ongoing requests beyond the
/// single Active Request already surfaced at the top of the Activity
/// screen — `my_requests_fixture.inProgressItems` is intentionally kept
/// disjoint from `queueTicket` so nothing is duplicated here.
class InProgressScreen extends StatelessWidget {
  const InProgressScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final items = my_requests_fixture.inProgressItems;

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
                AppBackButton(onPressed: onBack, semanticLabel: 'Back to Activity'),
                const SizedBox(width: 12),
                Text('In Progress', style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary)),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: items.isEmpty
                ? const EmptyState(
                    title: 'Nothing else in progress',
                    subtitle: 'Other ongoing requests will show up here once submitted.',
                  )
                : Column(
                    children: [for (final item in items) _InProgressRow(item: item)],
                  ),
          ),
        ],
      ),
    );
  }
}

class _InProgressRow extends StatelessWidget {
  const _InProgressRow({required this.item});

  final InProgressItem item;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(item.serviceName, style: AppFont.interBold(fontSize: AppFontSize.md, color: colors.textPrimary)),
                const SizedBox(height: 3),
                Text(item.ticketNumber, style: AppFont.interSemiBold(fontSize: 10.5, color: colors.textTertiary)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          StatusPill(data: StatusPillData(label: item.stageLabel, type: StatusType.informational)),
        ],
      ),
    );
  }
}