import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/repositories/request_repository.dart';
import '../models/models.dart';
import '../router/app_router.dart';
import '../widgets/load_builder.dart';
import '../widgets/screen.dart';
import '../widgets/tab_header.dart';
import 'home/reveal.dart';
import 'inbox/active_request_card.dart';
import 'inbox/my_requests_card.dart';
import 'inbox/transaction_history.dart';
import 'request_detail/cancel_request.dart';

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
/// Everything comes from [RequestRepository] and refreshes live when the
/// student's requests or the queue move. The Active Request card is hidden
/// when the student has nothing queued. View Request opens the request's
/// details; Cancel confirms first (B3).
class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key, this.onTapNotifications});

  final VoidCallback? onTapNotifications;

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  // Held in state: LoadBuilder subscribes once, and each call opens a
  // realtime channel.
  late final Stream<void> _changes = context.read<RequestRepository>().changes();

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
      padding: const EdgeInsets.only(bottom: 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TabHeader(onTapNotifications: widget.onTapNotifications),
          LoadBuilder<_InboxData>(
            load: () => _load(context.read<RequestRepository>()),
            reloadOn: _changes,
            builder: _buildLoaded,
          ),
        ],
      ),
    );
  }

  Widget _buildLoaded(BuildContext context, _InboxData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (data.ticket case final ticket?)
          Reveal(
            delay: 60,
            child: ActiveRequestCard(
              ticket: ticket,
              onViewRequest: ticket.requestId == null
                  ? null
                  : () => context.push(AppRoutes.requestDetailFor(ticket.requestId!)),
              onCancel: ticket.requestId == null || !ticket.canCancel
                  ? null
                  : () => confirmAndCancelRequest(context, ticket.requestId!),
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
    );
  }
}
