import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/screens/hygiene_screen.dart';
import 'helpers/test_app.dart';

/// Hygiene Essentials Granting: a single flat item list (no Granting/
/// Borrowing tabs, unlike School Supplies), checkbox selection, the
/// "View Items" cart, and the `fromHome`-driven back target (Home vs.
/// Inventory) with the "Back to Inventory" label staying static.
void main() {
  Future<void> pumpScreen(
    WidgetTester tester, {
    bool fromHome = false,
    VoidCallback? onBack,
    VoidCallback? onBackToHome,
  }) =>
      pumpTestApp(
        tester,
        HygieneScreen(
          fromHome: fromHome,
          onBack: onBack ?? () {},
          onBackToHome: onBackToHome ?? () {},
        ),
      );

  testWidgets('lists every hgItems entry with its name', (tester) async {
    await pumpScreen(tester);

    for (final name in [
      'Sanitary Napkins',
      'Soap',
      'Alcohol / Sanitizer',
      'Tissue / Wet Wipes',
      'Face Masks',
      'Toothbrush & Toothpaste',
    ]) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
  });

  testWidgets('out-of-stock items show "Out of stock" and cannot be selected', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Out of stock'), findsNWidgets(2));
    await selectItem(tester, 'Face Masks');
    expect(find.text('Select items'), findsOneWidget, reason: 'disabled checkbox ignored the tap');
  });

  testWidgets('selecting an item updates the bottom bar count', (tester) async {
    await pumpScreen(tester);
    expect(find.text('Select items'), findsOneWidget);

    await selectItem(tester, 'Sanitary Napkins');

    expect(find.text('item selected'), findsOneWidget);
    expect(find.text('View Items'), findsOneWidget);
  });

  testWidgets('Request Items shows the item-type toast and clears the selection', (tester) async {
    await pumpScreen(tester);
    await selectItem(tester, 'Sanitary Napkins');

    await submitCart(tester, 'Request Items');

    expect(find.text('1 item type. Pick up your items at the CICSSC Office.'), findsOneWidget);
    await tapDialogAction(tester, 'Done');
    await tester.pumpAndSettle();
    expect(find.text('Select items'), findsOneWidget);
  });

  testWidgets('fromHome:true routes the back button to onBackToHome, not onBack', (tester) async {
    var backCount = 0;
    var backToHomeCount = 0;
    await pumpScreen(
      tester,
      fromHome: true,
      onBack: () => backCount++,
      onBackToHome: () => backToHomeCount++,
    );

    await tester.tap(find.bySemanticsLabel('Back to Inventory'));
    await tester.pump();

    expect(backToHomeCount, 1);
    expect(backCount, 0);
  });

  testWidgets('fromHome:false routes the back button to onBack, not onBackToHome', (tester) async {
    var backCount = 0;
    var backToHomeCount = 0;
    await pumpScreen(
      tester,
      fromHome: false,
      onBack: () => backCount++,
      onBackToHome: () => backToHomeCount++,
    );

    await tester.tap(find.bySemanticsLabel('Back to Inventory'));
    await tester.pump();

    expect(backCount, 1);
    expect(backToHomeCount, 0);
  });
}
