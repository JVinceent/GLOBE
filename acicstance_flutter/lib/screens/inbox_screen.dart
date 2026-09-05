import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/fixtures/my_requests.dart' as my_requests_fixture;
import '../data/fixtures/transactions.dart' as transactions_fixture;
import '../router/app_router.dart';
import '../state/toast_store.dart';
import '../theme/app_theme.dart';
import '../widgets/screen.dart';
import 'home/reveal.dart';
import 'inbox/active_request_card.dart';
import 'inbox/in_line_panel.dart';
import 'inbox/my_requests_card.dart';
import 'inbox/transaction_history.dart';

/// Phase 5 — Activity (Queue & Transaction History).
class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Screen(
      scroll: true,
      bottom: false,
      padding: EdgeInsets.only(top: AppSpacing.sm, bottom: 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Reveal(
            delay: 60,
            child: ActiveRequestCard(
              ticket: transactions_fixture.queueTicket,
              onViewRequest: () => context
                  .read<ToastStore>()
                  .show('View Request — this screen isn’t built yet.'),
              onCancel: () => context
                  .read<ToastStore>()
                  .show('Cancel Request — this screen isn’t built yet.'),
            ),
          ),
          Reveal(
            delay: 120,
            child: InLinePanel(aheadCount: transactions_fixture.queueTicket.aheadCount),
          ),
          Reveal(
            delay: 180,
            child: MyRequestsCard(
              requestStatusCount: my_requests_fixture.requestStatusItems.length,
              inProgressCount: my_requests_fixture.inProgressItems.length,
              toReceiveCount: my_requests_fixture.toReceiveItems.length,
              toRateCount: my_requests_fixture.toRateItems.length,
              onRequestStatusPressed: () => context.push(AppRoutes.requestStatus),
              onInProgressPressed: () => context.push(AppRoutes.inProgress),
              onToReceivePressed: () => context.push(AppRoutes.toReceive),
              onToRatePressed: () => context.push(AppRoutes.toRate),
            ),
          ),
          Reveal(
            delay: 240,
            child: TransactionHistory(
              items: transactions_fixture.allTransactions,
              onViewAll: () => context.push(AppRoutes.activityHistory),
            ),
          ),
        ],
      ),
    );
  }
}