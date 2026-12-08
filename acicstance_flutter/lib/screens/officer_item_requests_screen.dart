import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/repositories/officer_repository.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/back_button.dart';
import '../widgets/app_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/load_builder.dart';
import '../widgets/screen.dart';
import '../widgets/section_header.dart';
import '../widgets/status_pill.dart';

/// The officer's item desk (B4): School Supplies, Hygiene, Reviewer Hub and
/// Inventory requests, live. Prepare a request (Mark ready) or reject it,
/// hand it over, and take borrowed items back — which puts them back in
/// stock. The stock was already reserved when the student asked.
///
/// Reached from Profile, officers only; the server enforces the role on
/// every read and action (`is_officer()`). The full officer console is B5.
class OfficerItemRequestsScreen extends StatefulWidget {
  const OfficerItemRequestsScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<OfficerItemRequestsScreen> createState() => _OfficerItemRequestsScreenState();
}

class _OfficerItemRequestsScreenState extends State<OfficerItemRequestsScreen> {
  late final Stream<void> _changes = context.read<OfficerRepository>().changes();

  /// Request ids with an action in flight, so a double tap can't send two.
  final _busy = <String>{};

  static String _actionLabel(OfficerItemRequest r, RequestState next) => switch (next) {
    RequestState.completed when r.slotStart != null => 'Attended — complete',
    RequestState.ready => 'Mark ready for pickup',
    RequestState.inProgress => 'Picked up — on loan',
    RequestState.completed when r.state == RequestState.inProgress => 'Returned',
    RequestState.completed => 'Picked up — complete',
    _ => next.label,
  };

  static String _doneMessage(OfficerItemRequest r, RequestState to) => switch (to) {
    RequestState.completed when r.slotStart != null => '${r.refCode} attended — completed.',
    RequestState.ready => '${r.refCode} is ready for pickup.',
    RequestState.inProgress => '${r.refCode} is on loan.',
    RequestState.completed when r.state == RequestState.inProgress => '${r.refCode} returned — back in stock.',
    RequestState.completed => '${r.refCode} completed.',
    RequestState.rejected => '${r.refCode} rejected — stock returned.',
    _ => '${r.refCode} updated.',
  };

  Future<void> _move(OfficerItemRequest r, RequestState to) async {
    if (_busy.contains(r.requestId)) return;
    final repo = context.read<OfficerRepository>();
    setState(() => _busy.add(r.requestId));
    try {
      final rejected = to == RequestState.rejected;
      if (!await confirmAppAction(
        context,
        title: rejected ? 'Reject ${r.refCode}?' : '${_actionLabel(r, to)}?',
        description: rejected
            ? 'The items go back into stock and ${r.studentName} sees the request as rejected.'
            : 'Update request ${r.refCode} for ${r.studentName}.',
        actionLabel: switch (to) {
          RequestState.rejected => 'Reject request',
          RequestState.ready => 'Mark ready',
          RequestState.inProgress => 'Mark picked up',
          RequestState.completed when r.slotStart != null => 'Mark attended',
          RequestState.completed when r.state == RequestState.inProgress => 'Mark returned',
          RequestState.completed => 'Complete request',
          _ => 'Update request',
        },
      ) || !mounted) {
        return;
      }
      await repo.advance(r.requestId, to);
      if (mounted) {
        await showAppMessage(context, title: 'Item request updated', description: _doneMessage(r, to), actionLabel: 'Done');
      }
    } on RequestException catch (e) {
      if (e.failure == RequestFailure.unknown) {
        FlutterError.reportError(FlutterErrorDetails(exception: e, library: 'officer'));
      }
      if (mounted) await showAppMessage(context, title: 'Couldn’t update the item request', description: e.message);
    } finally {
      if (mounted) setState(() => _busy.remove(r.requestId));
    }
  }

  /// A reservation the desk can't honour (slot called off, student asked at
  /// the desk). The place is freed for someone else (`cancel_request`).
  Future<void> _cancel(OfficerItemRequest r) async {
    if (_busy.contains(r.requestId)) return;
    final repo = context.read<OfficerRepository>();
    setState(() => _busy.add(r.requestId));
    try {
      if (!await confirmAppAction(
        context,
        title: 'Cancel ${r.refCode}?',
        description: 'This cancels ${r.studentName}’s reservation and frees the slot for someone else.',
        actionLabel: 'Cancel booking',
        cancelLabel: 'Keep booking',
      ) || !mounted) {
        return;
      }
      await repo.cancelRequest(r.requestId);
      if (mounted) {
        await showAppMessage(
          context,
          title: 'Reservation cancelled',
          description: '${r.refCode} has been cancelled.',
          actionLabel: 'Done',
        );
      }
    } on RequestException catch (e) {
      if (mounted) await showAppMessage(context, title: 'Couldn’t cancel the reservation', description: e.message);
    } finally {
      if (mounted) setState(() => _busy.remove(r.requestId));
    }
  }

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
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl)
                .copyWith(top: AppSpacing.md, bottom: AppSpacing.lg),
            child: Row(
              children: [
                AppBackButton(onPressed: widget.onBack, semanticLabel: 'Back to Profile'),
                const SizedBox(width: 12),
                Text(
                  'Item requests',
                  style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary),
                ),
              ],
            ),
          ),
          LoadBuilder<List<OfficerItemRequest>>(
            load: context.read<OfficerRepository>().itemRequests,
            reloadOn: _changes,
            builder: (context, requests) {
              if (requests.isEmpty) {
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                  child: const EmptyState(
                    title: 'No item requests waiting',
                    subtitle: 'New requests appear here live.',
                  ),
                );
              }
              final sections = <(String, List<OfficerItemRequest>)>[
                (
                  'New',
                  [
                    for (final r in requests)
                      if (r.state == RequestState.submitted) r,
                  ],
                ),
                (
                  'Reservations',
                  [
                    for (final r in requests)
                      if (r.slotStart != null && r.state == RequestState.approved) r,
                  ],
                ),
                (
                  'Ready for pickup',
                  [
                    for (final r in requests)
                      if (r.state == RequestState.ready) r,
                  ],
                ),
                (
                  'On loan',
                  [
                    for (final r in requests)
                      if (r.state == RequestState.inProgress) r,
                  ],
                ),
              ];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (title, list) in sections)
                    if (list.isNotEmpty) ...[
                      SectionHeader(title: '$title (${list.length})', variant: SectionHeaderVariant.small),
                      for (final r in list)
                        _RequestCard(
                          request: r,
                          busy: _busy.contains(r.requestId),
                          actionLabel: r.nextStep == null ? null : _actionLabel(r, r.nextStep!),
                          onAdvance: () => _move(r, r.nextStep!),
                          onReject: switch (r) {
                            _ when r.state == RequestState.submitted => () => _move(r, RequestState.rejected),
                            _ when r.slotStart != null && r.state == RequestState.approved => () => _cancel(r),
                            _ => null,
                          },
                          rejectLabel: r.slotStart != null ? 'Cancel' : 'Reject',
                        ),
                    ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.request,
    required this.busy,
    required this.actionLabel,
    required this.onAdvance,
    required this.onReject,
    this.rejectLabel = 'Reject',
  });

  final OfficerItemRequest request;
  final bool busy;
  final String? actionLabel;
  final VoidCallback onAdvance;
  final VoidCallback? onReject;
  final String rejectLabel;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final r = request;

    return AppCard(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  r.refCode,
                  style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary),
                ),
              ),
              StatusPill(
                data: StatusPillData(
                  label: r.state.labelFor(loan: r.isLoan).toUpperCase(),
                  type: switch (r.state) {
                    RequestState.ready => StatusType.positive,
                    RequestState.inProgress => StatusType.attention,
                    _ => StatusType.informational,
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            [r.studentName, r.srCode].nonNulls.join(' · '),
            style: AppFont.interSemiBold(fontSize: AppFontSize.base, color: colors.textSecondary),
          ),
          Text(
            [r.categoryName, if (r.slotStart case final start?) formatSlotTime(start)].join(' · '),
            style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textTertiary),
          ),
          const SizedBox(height: 10),
          for (final item in r.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                item.loan ? '${item.label} (borrow)' : item.label,
                style: AppFont.interBold(fontSize: AppFontSize.base, color: colors.textPrimary),
              ),
            ),
          if (actionLabel != null || onReject != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                if (onReject case final reject?) ...[
                  Expanded(
                    child: AppButton(
                      label: rejectLabel,
                      variant: AppButtonVariant.secondary,
                      onPressed: busy ? null : reject,
                    ),
                  ),
                  SizedBox(width: AppSpacing.md),
                ],
                if (actionLabel case final label?)
                  Expanded(
                    flex: 2,
                    child: AppButton(label: label, loading: busy, onPressed: onAdvance),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
