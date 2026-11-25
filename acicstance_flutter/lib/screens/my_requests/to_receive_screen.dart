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

/// My Requests -> To Receive: completed requests already ready for
/// pickup/claim, showing the service, transaction id, and pickup details.
class ToReceiveScreen extends StatelessWidget {
  const ToReceiveScreen({super.key, required this.onBack});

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
                Text('To Receive', style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary)),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: LoadBuilder<List<ToReceiveItem>>(
              load: context.read<RequestRepository>().toReceive,
              builder: (context, items) => items.isEmpty
                ? const EmptyState(
                    title: 'Nothing to receive',
                    subtitle: 'Completed requests ready for pickup will show up here.',
                  )
                : Column(
                    children: [for (final item in items) _ToReceiveRow(item: item)],
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToReceiveRow extends StatelessWidget {
  const _ToReceiveRow({required this.item});

  final ToReceiveItem item;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(item.serviceName, style: AppFont.interBold(fontSize: AppFontSize.md, color: colors.textPrimary)),
                    const SizedBox(height: 3),
                    Text(item.txnId, style: AppFont.interSemiBold(fontSize: 10.5, color: colors.textTertiary)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const StatusPill(data: StatusPillData(label: 'Ready', type: StatusType.positive)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.place_outlined, size: 14, color: colors.textTertiary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  item.pickupLocation,
                  style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.schedule_outlined, size: 14, color: colors.textTertiary),
              const SizedBox(width: 6),
              Text(item.readySince, style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}