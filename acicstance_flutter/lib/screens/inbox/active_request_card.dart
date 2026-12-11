import 'package:flutter/material.dart';

import '../../models/queue.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import 'queue_ahead_card.dart';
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
                        'Active Request',
                        style: AppFont.poppinsExtraBold(
                          fontSize: AppFontSize.xl - 3,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      'Your Ticket',
                      style: AppFont.interSemiBold(
                        fontSize: AppFontSize.sm,
                        color: colors.textPrimary,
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
                          color: colors.blueLight,
                        ),
                      ),
                    ),
                    Text(
                      ticket.myTicketNumber,
                      style: AppFont.interBold(
                        fontSize: AppFontSize.md,
                        color: colors.blueLight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                QueueAheadCard(aheadCount: ticket.aheadCount),
                const SizedBox(height: 30),
                QueueStepper(stages: ticket.stages),
                const SizedBox(height: 30),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Cancel',
                        variant: AppButtonVariant.secondary,
                        onPressed: onCancel,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppButton(
                        label: 'View Request',
                        onPressed: onViewRequest,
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
