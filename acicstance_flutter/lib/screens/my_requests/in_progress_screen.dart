import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/my_requests.dart';
import '../../theme/app_theme.dart';
import '../../widgets/back_button.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/screen.dart';
import '../inbox/queue_stepper.dart';
import 'in_progress_detail_screen.dart';
import '../../data/repositories/request_repository.dart';
import '../../models/models.dart';
import '../../widgets/load_builder.dart';

/// My Requests -> In Progress: other requests currently being processed,
/// deliberately excluding the single Active Request already shown at the
/// top of the Activity screen. Each card is deliberately minimal — service
/// name, queue count, and progress only. Transaction id, date, and any
/// per-service detail line (pages, materials, etc.) live one tap away on
/// [InProgressDetailScreen] via "View", not on the list itself.
class InProgressScreen extends StatelessWidget {
  const InProgressScreen({super.key, required this.onBack});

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
                Text('In Progress', style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary)),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: LoadBuilder<List<InProgressItem>>(
              load: context.read<RequestRepository>().inProgress,
              builder: (context, items) => items.isEmpty
                ? const EmptyState(
                    title: 'No other requests in progress',
                    subtitle: 'Your current request is already shown in the Active Request card.',
                  )
                : Column(
                    children: [for (final item in items) _InProgressCard(item: item)],
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A clean, minimal card — service name + "View" (which alone opens
/// [InProgressDetailScreen] for the full details), the "N people ahead of
/// you" panel, and the shared [QueueStepper]. Works for any service; there
/// is nothing here specific to Printing, School Supplies, etc.
class _InProgressCard extends StatelessWidget {
  const _InProgressCard({required this.item});

  final InProgressItem item;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        boxShadow: theme.shadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  item.serviceName,
                  style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl - 2, color: colors.textPrimary),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => InProgressDetailScreen(
                      item: item,
                      onBack: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('View Details', style: AppFont.interBold(fontSize: AppFontSize.base, color: colors.blueLight)),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_forward, size: 15, color: colors.blueLight),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: colors.surface2,
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '${item.aheadCount}',
                  style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xxl, color: colors.textPrimary),
                ),
                const SizedBox(width: 6),
                Text(
                  'people ahead of you',
                  style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          QueueStepper(stages: item.stages),
        ],
      ),
    );
  }
}