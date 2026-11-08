import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/repositories/request_repository.dart';
import '../models/models.dart';
import '../router/app_router.dart';
import '../state/toast_store.dart';
import '../theme/app_theme.dart';
import '../widgets/load_builder.dart';
import '../widgets/screen.dart';
import 'home/reveal.dart';
import 'inbox/active_request_card.dart';
import 'inbox/my_requests_card.dart';
import 'inbox/transaction_history.dart';

typedef _InboxData = ({
  QueueTicket? ticket,
  int requestStatusCount,
  int inProgressCount,
  int toReceiveCount,
  int toRateCount,
  List<Transaction> history,
});

/// Phase 5 — Activity (Queue & Transaction History).
///
/// Everything comes from [RequestRepository]. The Active Request card is
/// hidden when the student has nothing queued (always present in fixtures).
/// View Request / Cancel stay explicit stubs until BACKEND.md B3.
class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  static Future<_InboxData> _load(RequestRepository repo) async {
    final (ticket, status, inProgress, toReceive, toRate, history) = await (
      repo.activeTicket(),
      repo.requestStatus(),
      repo.inProgress(),
      repo.toReceive(),
      repo.toRate(),
      repo.history(),
    ).wait;
    return (
      ticket: ticket,
      requestStatusCount: status.length,
      inProgressCount: inProgress.length,
      toReceiveCount: toReceive.length,
      toRateCount: toRate.length,
      history: history,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Screen(
      scroll: true,
      bottom: false,
      padding: EdgeInsets.only(top: AppSpacing.sm, bottom: 110),
      child: LoadBuilder<_InboxData>(
        load: () => _load(context.read<RequestRepository>()),
        builder: (context, data) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (data.ticket case final ticket?)
              Reveal(
                delay: 60,
                child: ActiveRequestCard(
                  ticket: ticket,
                  onViewRequest: () => context.read<ToastStore>().show('View Request — this screen isn’t built yet.'),
                  onCancel: () => context.read<ToastStore>().show('Cancel Request — this screen isn’t built yet.'),
                ),
              ),
            Reveal(
              delay: 180,
              child: MyRequestsCard(
                requestStatusCount: data.requestStatusCount,
                inProgressCount: data.inProgressCount,
                toReceiveCount: data.toReceiveCount,
                toRateCount: data.toRateCount,
                onRequestStatusPressed: () => context.push(AppRoutes.requestStatus),
                onInProgressPressed: () => context.push(AppRoutes.inProgress),
                onToReceivePressed: () => context.push(AppRoutes.toReceive),
                onToRatePressed: () => context.push(AppRoutes.toRate),
              ),
            ),
            Reveal(
              delay: 240,
              child: TransactionHistory(
                items: data.history,
                onViewAll: () => context.push(AppRoutes.activityHistory),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
