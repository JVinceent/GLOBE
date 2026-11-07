import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/data/fixtures/my_requests.dart' as my_requests_fixture;
import 'package:acicstance_flutter/data/fixtures/transactions.dart' as transactions_fixture;
import 'package:acicstance_flutter/models/request.dart';
import 'package:acicstance_flutter/screens/inbox/active_request_card.dart';
import 'package:acicstance_flutter/screens/inbox_screen.dart';
import 'package:acicstance_flutter/state/toast_store.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';
import 'package:acicstance_flutter/widgets/app_toast.dart';

/// Behaviour of the Inbox ("Activity") tab: Active Request card (with
/// View Request / Cancel still explicit stubs), the My Requests grid
/// counts, and the Activity History preview that shows only resolved
/// (Completed/Cancelled) transactions.
void main() {
  Future<void> pumpInbox(WidgetTester tester, {bool withToast = false}) async {
    final theme = AppTheme.forMode(ThemeMode2.light);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ToastStore(),
        // AppThemeScope wraps the WHOLE MaterialApp (matching main.dart),
        // so AppToast — injected by `builder` above `home:` — can find it.
        child: AppThemeScope(
          theme: theme,
          child: MaterialApp(
            theme: theme.toThemeData(),
            builder: withToast ? (context, child) => Stack(children: [?child, const AppToast()]) : null,
            home: const InboxScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Mid-way through AppToast's enter tween — see CLAUDE.md (pumpAndSettle
  /// would run past the toast's lifetime).
  Future<void> pumpToast(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('Active Request card shows service, MY ticket number, and people ahead', (tester) async {
    await pumpInbox(tester);
    final ticket = transactions_fixture.queueTicket;

    expect(find.text('ACTIVE REQUEST'), findsOneWidget);
    expect(find.text(ticket.serviceName), findsWidgets);
    expect(find.text(ticket.myTicketNumber), findsOneWidget);
    // Regression: the "Your Ticket" slot once showed nowServingNumber.
    expect(find.text(ticket.nowServingNumber), findsNothing);
    expect(
      find.descendant(of: find.byType(ActiveRequestCard), matching: find.text('${ticket.aheadCount}')),
      findsOneWidget,
    );
    expect(find.text('people ahead of you'), findsOneWidget);
  });

  testWidgets('View Request and Cancel are still explicit stubs', (tester) async {
    await pumpInbox(tester, withToast: true);

    await tester.tap(find.text('View Request'));
    await pumpToast(tester);
    expect(find.text('View Request — this screen isn’t built yet.'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await pumpToast(tester);
    expect(find.text('Cancel Request — this screen isn’t built yet.'), findsOneWidget);
  });

  testWidgets('My Requests grid lists the four tabs', (tester) async {
    await pumpInbox(tester);

    expect(find.text('My Requests'), findsOneWidget);
    for (final label in ['Request Status', 'In Progress', 'To Receive', 'To Rate']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(my_requests_fixture.requestStatusItems, isNotEmpty);
  });

  testWidgets('Activity History previews only Completed/Cancelled transactions, max 3', (tester) async {
    await pumpInbox(tester);

    final resolved = transactions_fixture.allTransactions
        .where((t) => t.status == RequestStatus.completed || t.status == RequestStatus.cancelled)
        .toList();
    final unresolved = transactions_fixture.allTransactions.where((t) => !resolved.contains(t));

    for (final tx in resolved.take(3)) {
      expect(find.text(tx.id), findsOneWidget, reason: tx.id);
    }
    for (final tx in resolved.skip(3)) {
      expect(find.text(tx.id), findsNothing, reason: '${tx.id} is beyond the preview');
    }
    for (final tx in unresolved) {
      expect(find.text(tx.id), findsNothing, reason: '${tx.id} is not resolved');
    }
    expect(find.text('View All '), findsOneWidget);
  });
}
