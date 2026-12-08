import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/screens/school_supplies_screen.dart';
import 'helpers/test_app.dart';

/// School Supplies: Granting and Borrowing are two independent item
/// lists/selections (switching modes never touches the other mode's
/// selection), out-of-stock rows can't be selected, and submitting clears
/// only the CURRENT mode's selection. Still front-end only — a toast, no
/// real transaction (BACKEND.md B4 wires this to the backend).
void main() {
  Future<void> pumpScreen(WidgetTester tester, {VoidCallback? onBack}) =>
      pumpTestApp(tester, SchoolSuppliesScreen(onBack: onBack ?? () {}));

  /// Mode cards sit above the list — scroll back to them first, since
  /// selecting an item may have scrolled them off-screen.
  Future<void> tapMode(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('defaults to Granting mode, listing School Supplies items, nothing selected', (tester) async {
    await pumpScreen(tester);

    expect(find.text('SCHOOL SUPPLIES'), findsOneWidget);
    expect(find.text('Ballpen'), findsOneWidget);
    expect(find.text('Select items'), findsOneWidget);
  });

  testWidgets('switching to Borrowing mode lists School Essentials items instead', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('School Essentials Borrowing'));
    await tester.pumpAndSettle();

    expect(find.text('SCHOOL ESSENTIALS'), findsOneWidget);
    expect(find.text('Scientific Calculator'), findsOneWidget);
    expect(find.text('Ballpen'), findsNothing);
  });

  testWidgets('out-of-stock items (Folder, Correction Tape) show "Out of stock" and cannot be selected', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Out of stock'), findsNWidgets(2));
    await selectItem(tester, 'Folder');
    expect(find.text('Select items'), findsOneWidget);
  });

  testWidgets('a low-stock item (Scissors, avail 2) shows the Low stock label', (tester) async {
    await pumpScreen(tester);

    expect(find.text('2 available · Low stock'), findsOneWidget);
  });

  testWidgets('ticking then unticking an item updates the selection bar', (tester) async {
    await pumpScreen(tester);

    await selectItem(tester, 'Ballpen');
    expect(find.text('item selected'), findsOneWidget);

    await selectItem(tester, 'Ballpen');
    expect(find.text('Select items'), findsOneWidget);
  });

  testWidgets("switching modes preserves each mode's own selection independently", (tester) async {
    await pumpScreen(tester);

    await selectItem(tester, 'Ballpen');
    expect(find.text('item selected'), findsOneWidget);

    await tapMode(tester, 'School Essentials Borrowing');
    expect(find.text('Select items'), findsOneWidget);

    await tapMode(tester, 'School Supplies Granting');
    expect(find.text('item selected'), findsOneWidget);
  });

  testWidgets('Request Items (Granting) shows the request toast and clears the selection', (tester) async {
    var backCount = 0;
    await pumpScreen(tester, onBack: () => backCount++);
    await selectItem(tester, 'Ballpen');

    await submitCart(tester, 'Request Items');

    expect(find.text('1 item type. Pick up your items at the CICSSC Office.'), findsOneWidget);
    // Submitting doesn't leave the screen — only the header Back does.
    expect(backCount, 0);
    await tapDialogAction(tester, 'Done');
    await tester.pumpAndSettle();
    expect(find.text('Select items'), findsOneWidget);
  });

  testWidgets('Request to Borrow (Borrowing) shows the borrow-specific toast copy', (tester) async {
    await pumpScreen(tester);
    await tester.tap(find.text('School Essentials Borrowing'));
    await tester.pumpAndSettle();
    await selectItem(tester, 'Scientific Calculator');

    await submitCart(tester, 'Request to Borrow');

    expect(
      find.text('1 item type to borrow. You’ll be notified when your items are ready.'),
      findsOneWidget,
    );
  });

  testWidgets('tapping the Back button calls onBack', (tester) async {
    var backCount = 0;
    await pumpScreen(tester, onBack: () => backCount++);

    await tester.tap(find.bySemanticsLabel('Back to Home'));
    await tester.pump();

    expect(backCount, 1);
  });
}
