import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/screens/request_detail_screen.dart';

import 'helpers/test_app.dart';

/// View Request (B3): details of the student's request, live status, and
/// Cancel while it is still allowed. Fixture request TXN-0516 is the Inbox's
/// active ticket.
void main() {
  testWidgets('shows the ticket, queue position and print settings', (tester) async {
    await pumpTestApp(tester, RequestDetailScreen(requestId: 'TXN-0516', onBack: () {}));

    expect(find.text('Free Printing'), findsOneWidget);
    expect(find.text('#24-01059 · TXN-0516'), findsOneWidget);
    expect(find.text('IN QUEUE'), findsOneWidget);
    expect(find.text('3 people ahead of you'), findsOneWidget);
    expect(find.text('Now serving #24-01047'), findsOneWidget);
    expect(find.text('Thesis_Chapter_3.pdf'), findsOneWidget);
    expect(find.text('₱4.50'), findsOneWidget);
    expect(find.text('Cancel request'), findsOneWidget);
  });

  testWidgets('cancelling updates the status live and hides Cancel', (tester) async {
    await pumpTestApp(tester, RequestDetailScreen(requestId: 'TXN-0516', onBack: () {}));

    await tester.ensureVisible(find.text('Cancel request'));
    await tester.tap(find.text('Cancel request'));
    await tester.pumpAndSettle();
    // The confirm sheet's own button has the same label; it's the last one.
    await tester.tap(find.text('Cancel request').last);
    await pumpToast(tester);
    expect(find.text('Request cancelled.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('CANCELLED'), findsOneWidget);
    expect(find.text('Cancel request'), findsNothing);
  });

  testWidgets('an item request shows its items, the loan stepper and no queue (B4)', (tester) async {
    await pumpTestApp(tester, RequestDetailScreen(requestId: 'TXN-0518', onBack: () {}));

    expect(find.text('School Essentials Borrowing'), findsOneWidget);
    expect(find.text('ON LOAN'), findsOneWidget);
    expect(find.text('1 × Scientific Calculator'), findsOneWidget);
    expect(find.text('Return to'), findsOneWidget);
    expect(find.text('On loan'), findsOneWidget, reason: 'stepper stage');
    expect(find.text('Returned'), findsOneWidget, reason: 'stepper stage');
    expect(find.textContaining('ahead of you'), findsNothing);
    expect(find.text('Cancel request'), findsNothing, reason: 'it is already with the student');
  });

  testWidgets('an unknown request shows a not-found message', (tester) async {
    await pumpTestApp(tester, RequestDetailScreen(requestId: 'nope', onBack: () {}));
    expect(find.text('Request not found'), findsOneWidget);
  });
}
