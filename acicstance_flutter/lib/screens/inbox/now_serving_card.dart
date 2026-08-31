import 'package:flutter/material.dart';
import '../../models/queue.dart';
import '../../theme/app_theme.dart';

/// Ports `.ns-card` ("Now Serving", ~line 1124) — front-end queue
/// simulation only, fixture data (Migration.md Phase 5: "do not invent a
/// live queue backend"), via acicstance-app's
/// `app/screens/inbox/NowServingCard.tsx`.
class NowServingCard extends StatelessWidget {
  const NowServingCard({super.key, required this.ticket});

  final QueueTicket ticket;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;

    return Container(
      margin: EdgeInsets.only(left: AppSpacing.xxl, right: AppSpacing.xxl, top: AppSpacing.sm, bottom: AppSpacing.lg),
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
          Text(
            'NOW SERVING',
            style: AppFont.interBold(fontSize: AppFontSize.sm, color: colors.textTertiary)
                .copyWith(letterSpacing: AppLetterSpacing.wider),
          ),
          const SizedBox(height: 8),
          Text(
            ticket.nowServingNumber,
            style: AppFont.poppinsExtraBold(fontSize: AppFontSize.display, color: colors.textPrimary),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: RichText(
              text: TextSpan(
                style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary),
                children: [
                  const TextSpan(text: 'Your ticket is '),
                  TextSpan(
                    text: ticket.myTicketNumber,
                    style: AppFont.interBold(fontSize: AppFontSize.base, color: colors.blueLight),
                  ),
                  TextSpan(
                    text: ' — ${ticket.aheadCount} ticket${ticket.aheadCount == 1 ? '' : 's'} ahead of you',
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
