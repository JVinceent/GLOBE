import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/back_button.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/screen.dart';
import '../../widgets/status_pill.dart';
import '../../data/repositories/request_repository.dart';
import '../../models/models.dart';
import '../../widgets/load_builder.dart';

/// My Requests -> Request Status: requests still awaiting approval or
/// review, each showing whether it's Pending, Approved, or Rejected.
/// Reached only from the Activity screen's My Requests grid.
class RequestStatusScreen extends StatelessWidget {
  const RequestStatusScreen({super.key, required this.onBack});

  final VoidCallback onBack;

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
                AppBackButton(onPressed: onBack, semanticLabel: 'Back to Activity'),
                const SizedBox(width: 12),
                Text('Request Status', style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary)),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: LoadBuilder<List<RequestStatusItem>>(
              load: context.read<RequestRepository>().requestStatus,
              builder: (context, items) => items.isEmpty
                ? const EmptyState(
                    title: 'No pending requests',
                    subtitle: 'Requests awaiting approval or review will show up here.',
                  )
                : Column(
                    children: [for (final item in items) _RequestStatusRow(item: item)],
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestStatusRow extends StatelessWidget {
  const _RequestStatusRow({required this.item});

  final RequestStatusItem item;

  StatusPillData get _pill {
    switch (item.status) {
      case ApprovalStatus.pending:
        return const StatusPillData(label: 'Pending', type: StatusType.attention);
      case ApprovalStatus.approved:
        return const StatusPillData(label: 'Approved', type: StatusType.positive);
      case ApprovalStatus.rejected:
        return const StatusPillData(label: 'Rejected', type: StatusType.unavailable);
    }
  }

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
                Text('${item.id} \u00b7 ${item.date}', style: AppFont.interSemiBold(fontSize: 10.5, color: colors.textTertiary)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          StatusPill(data: _pill),
        ],
      ),
    );
  }
}