import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/repositories/request_repository.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/back_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/load_builder.dart';
import '../widgets/screen.dart';
import '../widgets/status_pill.dart';
import 'inbox/queue_stepper.dart';
import 'inventory/detail_row.dart';
import 'request_detail/cancel_request.dart';
import 'resource_request/submit_items.dart';

/// View Request (B3 — was a stub): one of the student's requests with its
/// live status, queue position and print settings, and Cancel while it is
/// still allowed. Reuses Inventory's [DetailList] and the Inbox's
/// [QueueStepper] so it reads like the rest of the app.
class RequestDetailScreen extends StatefulWidget {
  const RequestDetailScreen({super.key, required this.requestId, required this.onBack});

  final String requestId;
  final VoidCallback onBack;

  @override
  State<RequestDetailScreen> createState() => _RequestDetailScreenState();
}

class _RequestDetailScreenState extends State<RequestDetailScreen> {
  late final Stream<void> _changes = context.read<RequestRepository>().changes();

  static StatusPillData _pill(RequestState s, {required bool loan}) => StatusPillData(
    label: s.labelFor(loan: loan).toUpperCase(),
    type: switch (s) {
      RequestState.ready || RequestState.completed || RequestState.approved => StatusType.positive,
      RequestState.inProgress => StatusType.attention,
      RequestState.rejected || RequestState.cancelled => StatusType.unavailable,
      RequestState.submitted || RequestState.queued => StatusType.informational,
    },
  );

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;

    return Screen(
      scroll: true,
      bottom: false,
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
                Text('Request details', style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary)),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: LoadBuilder<RequestDetail?>(
              load: () => context.read<RequestRepository>().request(widget.requestId),
              reloadOn: _changes,
              builder: (context, detail) => detail == null
                  ? const EmptyState(title: 'Request not found', subtitle: 'It may have been removed.')
                  : _Body(detail: detail, pill: _pill(detail.state, loan: detail.isLoan)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.detail, required this.pill});

  final RequestDetail detail;
  final StatusPillData pill;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final job = detail.print;
    // Queue position only means something for a print job (items don't queue).
    final open = job != null && (detail.state == RequestState.queued || detail.state == RequestState.inProgress);
    final stages = job != null || detail.items.isEmpty
        ? printStages(detail.state)
        : itemStages(detail.state, loan: detail.isLoan);
    final t = detail.createdAt;
    final submitted =
        '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')} '
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      detail.serviceName,
                      style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary),
                    ),
                  ),
                  StatusPill(data: pill),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                [detail.ticketNumber, detail.refCode].nonNulls.join(' · '),
                style: AppFont.interBold(fontSize: AppFontSize.md, color: colors.textSecondary),
              ),
              if (open) ...[
                const SizedBox(height: 16),
                Text(
                  detail.state == RequestState.queued
                      ? '${detail.aheadCount} ${detail.aheadCount == 1 ? 'person' : 'people'} ahead of you'
                      : 'Your file is being printed',
                  style: AppFont.interSemiBold(fontSize: AppFontSize.base, color: colors.textPrimary),
                ),
                if (detail.nowServing case final serving?)
                  Text(
                    'Now serving $serving',
                    style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textTertiary),
                  ),
              ],
              if (detail.slotStart == null &&
                  detail.state != RequestState.cancelled &&
                  detail.state != RequestState.rejected) ...[
                const SizedBox(height: 24),
                QueueStepper(stages: stages),
              ],
            ],
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        DetailList(
          rows: [
            if (job != null) ...[
              ('File', job.fileName),
              ('Paper type', job.paper),
              ('Color type', job.color),
              ('Print quality', job.quality),
              ('Page arrangement', job.arrangement),
              ('Pages to print', job.pagesLabel),
              ('Copies', '${job.copies}'),
              ('Total', '₱${job.total.toStringAsFixed(2)}'),
            ],
            for (final item in detail.items) (item.loan ? 'Borrowing' : 'Item', '${item.qty} × ${item.name}'),
            if (detail.isLoan) ('Return to', detail.pickupLocation ?? 'CICSSC Office'),
            if (detail.slotStart case final start?) ('Slot', formatSlotTime(start)),
            ('Submitted', submitted),
            if (detail.pickupLocation case final place?) ('Pick up at', place),
          ],
        ),
        if (detail.canRequestAgain) ...[
          SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'Request again',
            onPressed: () => submitItemRequest(
              context,
              [for (final i in detail.items) ItemRequestLine(itemId: i.itemId ?? i.name, name: i.name, qty: i.qty)],
              successMessage: 'Requested again — you’ll be notified once it’s ready.',
            ),
          ),
        ],
        if (detail.canCancel) ...[
          SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'Cancel request',
            variant: AppButtonVariant.secondary,
            onPressed: () => confirmAndCancelRequest(context, detail.id),
          ),
        ],
      ],
    );
  }
}
