import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:acicstance_flutter/router/app_router.dart';
import 'package:acicstance_flutter/data/fixture_data/my_requests.dart' as my_requests_fixture;
import 'package:acicstance_flutter/data/fixture_data/transactions.dart' as transactions_fixture;
import 'package:acicstance_flutter/models/request.dart';
import 'package:acicstance_flutter/screens/inbox/active_request_card.dart';
import 'package:acicstance_flutter/screens/inbox_screen.dart';
import 'helpers/test_app.dart';

/// Behaviour of the Inbox ("Activity") tab: Active Request card (View
/// Request opens details, Cancel confirms then cancels), the My Requests grid
/// counts, and the Activity History preview that shows only resolved
/// (Completed/Cancelled) transactions.
void main() {
  Future<void> pumpInbox(WidgetTester tester, {bool withToast = false}) =>
      pumpTestApp(tester, const InboxScreen(), withToast: withToast);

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

  testWidgets('View Request opens the request details', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const InboxScreen()),
        GoRoute(path: AppRoutes.requestDetail, builder: (_, state) => Text('detail:${state.pathParameters['requestId']}')),
      ],
    );
    await tester.pumpWidget(testApp(Router.withConfig(config: router)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('View Request'));
    await tester.pumpAndSettle();
    expect(find.text('detail:${transactions_fixture.queueTicket.requestId}'), findsOneWidget);
  });

  testWidgets('Cancel asks first, then cancels and the Active Request card disappears', (tester) async {
    await pumpInbox(tester, withToast: true);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Cancel this request?'), findsOneWidget);

    // Backing out keeps the request.
    await tester.tap(find.text('Keep it'));
    await tester.pumpAndSettle();
    expect(find.byType(ActiveRequestCard), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel request'));
    await pumpToast(tester);
    expect(find.text('Request cancelled.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(ActiveRequestCard), findsNothing);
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
