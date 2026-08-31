import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/fixtures/transactions.dart' as transactions_fixture;
import '../state/toast_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/screen.dart';
import 'home/reveal.dart';
import 'inbox/now_serving_card.dart';
import 'inbox/progress_card.dart';
import 'inbox/transaction_history.dart';

/// Phase 5 — Notifications, Queue & Transaction History.
///
/// Ports INDEX.HTML's `#notificationsView` (~line 1122): the "Now Serving"
/// queue ticket, its progress tracker, and Transaction History with its
/// View all/Show less toggle, via acicstance-app's `app/screens/Inbox.tsx`.
/// Entirely front-end simulation over fixture data
/// (`lib/data/fixtures/transactions.dart`, ported in Phase 0) — there is no
/// live queue backend, matching Migration.md Phase 5 exactly.
///
/// [Reveal] is Phase 4's mount-entrance primitive (screens/home/reveal.dart)
/// — reused as-is rather than duplicated, per Migration.md's "don't
/// duplicate shared components" rule.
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
            child: NowServingCard(ticket: transactions_fixture.queueTicket),
          ),
          Reveal(
            delay: 60,
            child: ProgressCard(
              waitLabel: transactions_fixture.queueTicket.waitMinutesLabel,
              stages: transactions_fixture.queueTicket.stages,
            ),
          ),
          Reveal(
            delay: 120,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(bottom: AppSpacing.lg),
              child: AppButton(
                label: 'Add Transaction',
                onPressed: () => context
                    .read<ToastStore>()
                    .show('Add Transaction — this screen isn’t built yet.'),
              ),
            ),
          ),
          Reveal(
            delay: 180,
            child: TransactionHistory(
              defaultItems: transactions_fixture.txDefault,
              moreItems: transactions_fixture.txMore,
            ),
          ),
        ],
      ),
    );
  }
}
