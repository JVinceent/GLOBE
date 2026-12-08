import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/screens/officer_item_requests_screen.dart';

import 'helpers/test_app.dart';

/// The officer's item desk (B4) over the fixture desk: one new supplies
/// request (TXN-0520, given) and one calculator on loan (TXN-0518).
void main() {
  testWidgets('groups open requests by stage with student and items', (tester) async {
    await pumpTestApp(tester, OfficerItemRequestsScreen(onBack: () {}));

    expect(find.text('NEW (1)'), findsOneWidget);
    expect(find.text('ON LOAN (1)'), findsOneWidget);
    expect(find.text('Maria Santos · 22-01234'), findsOneWidget);
    expect(find.text('School Supplies Granting'), findsOneWidget);
    expect(find.text('2 × Notebook'), findsOneWidget);
    expect(find.text('1 × Scientific Calculator (borrow)'), findsOneWidget);
    expect(find.text('Mark ready for pickup'), findsOneWidget);
    expect(find.text('Reject'), findsOneWidget);
    expect(find.text('Returned'), findsOneWidget);
  });

  testWidgets('a given request goes ready → picked up and leaves the desk', (tester) async {
    await pumpTestApp(tester, OfficerItemRequestsScreen(onBack: () {}));

    await tester.tap(find.text('Mark ready for pickup'));
    await tapDialogAction(tester, 'Mark ready');
    expect(find.text('TXN-0520 is ready for pickup.'), findsOneWidget);
    await tapDialogAction(tester, 'Done');
    await tester.pumpAndSettle();
    expect(find.text('READY FOR PICKUP (1)'), findsOneWidget);
    expect(find.text('Reject'), findsNothing, reason: 'only new requests can be rejected');

    await tester.tap(find.text('Picked up — complete'));
    await tapDialogAction(tester, 'Complete request');
    expect(find.text('TXN-0520 completed.'), findsOneWidget);
    await tapDialogAction(tester, 'Done');
    await tester.pumpAndSettle();
    expect(find.text('TXN-0520'), findsNothing);
  });

  testWidgets('returning a loan takes it off the desk', (tester) async {
    await pumpTestApp(tester, OfficerItemRequestsScreen(onBack: () {}));

    await tester.ensureVisible(find.text('Returned'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Returned'));
    await tapDialogAction(tester, 'Mark returned');
    expect(find.text('TXN-0518 returned — back in stock.'), findsOneWidget);
    await tapDialogAction(tester, 'Done');
    await tester.pumpAndSettle();
    expect(find.text('TXN-0518'), findsNothing);
  });

  testWidgets('rejecting asks first, then removes the request', (tester) async {
    await pumpTestApp(tester, OfficerItemRequestsScreen(onBack: () {}));

    await tester.tap(find.text('Reject'));
    await pumpDialog(tester);
    expect(find.text('Reject TXN-0520?'), findsOneWidget);
    await tapDialogAction(tester, 'Reject request');
    expect(find.text('TXN-0520 rejected — stock returned.'), findsOneWidget);
    await tapDialogAction(tester, 'Done');
    await tester.pumpAndSettle();
    expect(find.text('NEW (1)'), findsNothing);
  });
}
