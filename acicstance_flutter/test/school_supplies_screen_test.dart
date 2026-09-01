import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/screens/school_supplies_screen.dart';
import 'package:acicstance_flutter/state/toast_store.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';
import 'package:acicstance_flutter/widgets/app_toast.dart';

/// Behavioral parity for School Supplies against acicstance-app's
/// `app/screens/SchoolSupplies.tsx`: Granting and Borrowing are two
/// entirely independent item lists/carts (switching modes never touches the
/// other mode's in-progress state), quantity is capped at `avail`, the
/// stepper locks once an item is out of stock or already added, and
/// Continue clears only the CURRENT mode's cart while leaving the other
/// mode's untouched — Migration.md's front-end-only rule (no real
/// transaction, just a prototype toast).
void main() {
  Future<void> pumpScreen(WidgetTester tester, {VoidCallback? onBack}) async {
    final theme = AppTheme.forMode(ThemeMode2.light);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ToastStore(),
        child: AppThemeScope(
          theme: theme,
          child: MaterialApp(
            theme: theme.toThemeData(),
            builder: (context, child) => Stack(children: [?child, const AppToast()]),
            home: SchoolSuppliesScreen(onBack: onBack ?? () {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('defaults to Granting mode, listing School Supplies items', (tester) async {
    await pumpScreen(tester);

    expect(find.text('SCHOOL SUPPLIES'), findsOneWidget);
    expect(find.text('Ballpen'), findsOneWidget);
    expect(find.text('No items selected yet'), findsOneWidget);
  });

  testWidgets('switching to Borrowing mode lists School Essentials items instead', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('School Essentials Borrowing'));
    await tester.pumpAndSettle();

    expect(find.text('SCHOOL ESSENTIALS'), findsOneWidget);
    expect(find.text('Calculator'), findsOneWidget);
    expect(find.text('Ballpen'), findsNothing);
  });

  testWidgets('out-of-stock items (Folder, Correction Tape) show Unavailable and a frozen stepper', (tester) async {
    await pumpScreen(tester);

    // ssGrantingItems has two avail:0 entries — Folder and Correction Tape.
    expect(find.text('Out of stock'), findsNWidgets(2));
    expect(find.text('Unavailable'), findsNWidgets(2));
  });

  testWidgets('a low-stock item (Scissors, avail 2) shows the Low stock label', (tester) async {
    await pumpScreen(tester);

    expect(find.text('2 available · Low stock'), findsOneWidget);
  });

  testWidgets('adding an item shows it in Selected Items and marks the row Added', (tester) async {
    await pumpScreen(tester);

    // Ballpen's row: tap its "Add Item" button (the first one — Ballpen is
    // first in ssGrantingItems).
    await tester.tap(find.text('Add Item').first);
    await tester.pumpAndSettle();

    expect(find.text('✓ Added'), findsOneWidget);
    expect(find.text('No items selected yet'), findsNothing);
    expect(find.text('SELECTED ITEMS'), findsOneWidget);
    // Ballpen now appears twice: once in the browse list, once in the cart.
    expect(find.text('Ballpen'), findsNWidgets(2));
  });

  testWidgets('removing an added item clears it back to "No items selected yet"', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Add Item').first);
    await tester.pumpAndSettle();
    expect(find.text('✓ Added'), findsOneWidget);

    await tester.ensureVisible(find.text('Remove'));
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    expect(find.text('No items selected yet'), findsOneWidget);
    expect(find.text('Add Item').first, findsOneWidget);
  });

  testWidgets('switching modes preserves each mode\'s own cart independently', (tester) async {
    await pumpScreen(tester);

    // Add Ballpen in Granting mode.
    await tester.tap(find.text('Add Item').first);
    await tester.pumpAndSettle();
    expect(find.text('✓ Added'), findsOneWidget);

    // Switch to Borrowing — its cart starts empty, Granting's pick is untouched.
    await tester.tap(find.text('School Essentials Borrowing'));
    await tester.pumpAndSettle();
    expect(find.text('No items selected yet'), findsOneWidget);

    // Switch back to Granting — Ballpen is still added.
    await tester.tap(find.text('School Supplies Granting'));
    await tester.pumpAndSettle();
    expect(find.text('✓ Added'), findsOneWidget);
  });

  testWidgets('Continue (Granting) shows the request toast and clears the cart', (tester) async {
    var backCount = 0;
    await pumpScreen(tester, onBack: () => backCount++);

    await tester.tap(find.text('Add Item').first);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Continue to Request →'));
    await tester.tap(find.text('Continue to Request →'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Request sent for 1 item type — pick up at the CICS help desk.'), findsOneWidget);
    // Continue doesn't navigate away — matches the source's own behavior
    // (closeSchoolSupplies() is only reachable via the header Back button).
    expect(backCount, 0);
    await tester.pumpAndSettle();
    expect(find.text('No items selected yet'), findsOneWidget);
  });

  testWidgets('Continue (Borrowing) shows the borrow-specific toast copy', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('School Essentials Borrowing'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Item').first);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Continue to Borrow →'));
    await tester.tap(find.text('Continue to Borrow →'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(
      find.text('Borrow request sent for 1 item type — you’ll be notified once it’s ready.'),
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
