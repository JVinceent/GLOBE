import 'package:flutter/material.dart';
import '../../models/queue.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';

/// Ports the reference "Activity" screen's Active Request card: a thin
/// brand-gradient accent strip along the top edge, an `ACTIVE REQUEST`
/// eyebrow, service name + ticket number, an "N people ahead of you"
/// panel, a circle+connector-line stepper (Uploaded→Queued→Printing→
/// Ready), and View Request/Cancel actions.
class ActiveRequestCard extends StatelessWidget {
  const ActiveRequestCard({
    super.key,
    required this.ticket,
    this.onViewRequest,
    this.onCancel,
  });

  final QueueTicket ticket;
  final VoidCallback? onViewRequest;
  final VoidCallback? onCancel;

  static const _stageCircleSize = 32.0;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;

    return Container(
      margin: EdgeInsets.only(left: AppSpacing.xxl, right: AppSpacing.xxl, top: AppSpacing.sm, bottom: AppSpacing.lg),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        boxShadow: theme.shadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Brand-gradient accent strip along the card's top edge.
          Container(
            height: 3,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [colors.blueMid, colors.cyan],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'ACTIVE REQUEST',
                  style: AppFont.interBold(fontSize: AppFontSize.sm, color: colors.blueLight)
                      .copyWith(letterSpacing: AppLetterSpacing.wider),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        ticket.serviceName,
                        style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Your Ticket',
                          style: AppFont.interSemiBold(fontSize: AppFontSize.sm, color: colors.textTertiary),
                        ),
                        Text(
                          ticket.nowServingNumber,
                          style: AppFont.interBold(fontSize: AppFontSize.md, color: colors.textPrimary),
                        ),
                      ],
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
                        '${ticket.aheadCount}',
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
                const SizedBox(height: 20),
                _Stepper(stages: ticket.stages, colors: colors),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: AppButton(label: 'View Request', onPressed: onViewRequest),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppButton(label: 'Cancel', variant: AppButtonVariant.secondary, onPressed: onCancel),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The circle+connector-line row: each stage occupies an equal-width cell
/// containing [line-left, circle, line-right] so that adjoining cells'
/// half-segments meet exactly at the cell boundary, forming one continuous
/// connector between circle centers regardless of label width.
class _Stepper extends StatelessWidget {
  const _Stepper({required this.stages, required this.colors});

  final List<QueueStage> stages;
  final ThemeColors colors;

  Color _lineColor(int segmentIndex) {
    if (segmentIndex < 0 || segmentIndex >= stages.length) return Colors.transparent;
    return stages[segmentIndex].state == QueueStageState.done ? colors.blueLight : colors.border;
  }

  Widget _circle(QueueStageState state) {
    const size = ActiveRequestCard._stageCircleSize;
    switch (state) {
      case QueueStageState.done:
        return Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: colors.blueLight, shape: BoxShape.circle),
          child: const Icon(Icons.check, size: 16, color: Colors.white),
        );
      case QueueStageState.active:
        return Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: colors.blueLight, shape: BoxShape.circle),
          child: Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          ),
        );
      case QueueStageState.pending:
        return Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: colors.surface2, shape: BoxShape.circle),
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: colors.border, shape: BoxShape.circle),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < stages.length; i++)
          Expanded(
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: Container(height: 2, color: i == 0 ? Colors.transparent : _lineColor(i - 1))),
                    _circle(stages[i].state),
                    Expanded(
                      child: Container(
                        height: 2,
                        color: i == stages.length - 1 ? Colors.transparent : _lineColor(i),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  stages[i].label,
                  textAlign: TextAlign.center,
                  style: stages[i].state != QueueStageState.pending
                      ? AppFont.interBold(fontSize: 11, color: colors.textSecondary)
                      : AppFont.interSemiBold(fontSize: 11, color: colors.textTertiary),
                ),
              ],
            ),
          ),
      ],
    );
  }
}