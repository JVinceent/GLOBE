import 'package:flutter/material.dart';

import '../../models/queue.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import 'queue_stepper.dart';

/// Ports the reference "Activity" screen's Active Request card: a thin
/// brand-gradient accent strip along the top edge, an `ACTIVE REQUEST`
/// eyebrow, service name + ticket number, an "N people ahead of you"
/// panel, the shared [QueueStepper] (Uploaded→Queued→Printing→Ready), and
/// View Request/Cancel actions.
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

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;

    return Container(
      margin: EdgeInsets.only(
        left: AppSpacing.xxl,
        right: AppSpacing.xxl,
        top: AppSpacing.sm,
        bottom: AppSpacing.lg,
      ),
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
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        'ACTIVE REQUEST',
                        style: AppFont.interBold(
                          fontSize: AppFontSize.sm,
                          color: colors.blueLight,
                        ).copyWith(letterSpacing: AppLetterSpacing.wider),
                      ),
                    ),
                    Text(
                      'Your Ticket',
                      style: AppFont.interSemiBold(
                        fontSize: AppFontSize.sm,
                        color: colors.textTertiary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        ticket.serviceName,
                        style: AppFont.poppinsExtraBold(
                          fontSize: AppFontSize.xl,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      ticket.nowServingNumber,
                      style: AppFont.interBold(
                        fontSize: AppFontSize.md,
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    color: colors.surface2,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        '${ticket.aheadCount}',
                        style: AppFont.poppinsExtraBold(
                          fontSize: AppFontSize.xxl,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'people ahead of you',
                        style: AppFont.interRegular(
                          fontSize: AppFontSize.base,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                QueueStepper(stages: ticket.stages),
                const SizedBox(height: 30),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: AppButton(
                        label: 'View Request',
                        onPressed: onViewRequest,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppButton(
                        label: 'Cancel',
                        variant: AppButtonVariant.secondary,
                        onPressed: onCancel,
                      ),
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
