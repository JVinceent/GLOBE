import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/my_requests.dart';
import '../../state/toast_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/back_button.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/screen.dart';
import '../../data/repositories/request_repository.dart';
import '../../models/models.dart';
import '../../widgets/load_builder.dart';

/// My Requests -> To Rate: completed services the student hasn't rated
/// yet, each with a clear "Rate Service" action. Rating flow isn't built
/// yet, so the action stubs through the shared [ToastStore] pattern used
/// elsewhere in the app (e.g. Active Request's View Request/Cancel).
class ToRateScreen extends StatelessWidget {
  const ToRateScreen({super.key, required this.onBack});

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
                Text('To Rate', style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary)),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: LoadBuilder<List<ToRateItem>>(
              load: context.read<RequestRepository>().toRate,
              builder: (context, items) => items.isEmpty
                ? const EmptyState(
                    title: "You're all caught up",
                    subtitle: 'Completed services you haven\u2019t rated yet will show up here.',
                  )
                : Column(
                    children: [
                      for (final item in items)
                        _ToRateRow(
                          item: item,
                          onRatePressed: () => context
                              .read<ToastStore>()
                              .show('Rate Service — this screen isn\u2019t built yet.'),
                        ),
                    ],
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToRateRow extends StatelessWidget {
  const _ToRateRow({required this.item, required this.onRatePressed});

  final ToRateItem item;
  final VoidCallback onRatePressed;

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
                Text(
                  '${item.txnId} \u00b7 Completed ${item.completedDate}',
                  style: AppFont.interSemiBold(fontSize: 10.5, color: colors.textTertiary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 132,
            child: AppButton(
              label: 'Rate Service',
              variant: AppButtonVariant.secondary,
              fullWidth: false,
              onPressed: onRatePressed,
            ),
          ),
        ],
      ),
    );
  }
}