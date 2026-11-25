import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/data/fixture_data/reviewer_hub.dart';
import 'package:acicstance_flutter/screens/reviewer_hub_screen.dart';
import 'helpers/test_app.dart';

/// Reviewer Hub: checkbox selection over `rhItems`, the "Request to
/// Borrow" cart action, the "resource type(s)" / "the CICSSC Office will
/// process this shortly" toast wording (distinct from Hygiene/School
/// Supplies), the same `fromHome`-driven back target as Hygiene, and the
/// plain static "Back" semantic label.
void main() {
  Future<void> pumpScreen(
    WidgetTester tester, {
    bool fromHome = false,
    VoidCallback? onBack,
    VoidCallback? onBackToHome,
  }) =>
      pumpTestApp(
        tester,
        ReviewerHubScreen(
          fromHome: fromHome,
          onBack: onBack ?? () {},
          onBackToHome: onBackToHome ?? () {},
        ),
      );

  testWidgets('lists every rhItems entry', (tester) async {
    await pumpScreen(tester);

    for (final item in rhItems) {
      await tester.ensureVisible(find.text(item.name));
      expect(find.text(item.name), findsOneWidget, reason: item.name);
    }
  });

  testWidgets('the out-of-stock item (Modules) shows "Out of stock" and cannot be selected', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Out of stock'), findsOneWidget);
    await selectItem(tester, 'Modules');
    expect(find.text('Select items'), findsOneWidget);
  });

  testWidgets('selecting physical and digital items counts both', (tester) async {
    await pumpScreen(tester);

    await selectItem(tester, 'Subject Reviewers');
    await selectItem(tester, 'Recorded Lecture Access Codes / Links');

    expect(find.text('items selected'), findsOneWidget);
    expect(find.text('2'), findsWidgets);
  });

  testWidgets('Request to Borrow shows the resource-type toast wording, distinct from Hygiene', (tester) async {
    await pumpScreen(tester);
    await selectItem(tester, 'Subject Reviewers');

    await submitCart(tester, 'Request to Borrow');

    expect(
      find.text('Request sent for 1 resource type — the CICSSC Office will process this shortly.'),
      findsOneWidget,
    );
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

    await tester.tap(find.bySemanticsLabel('Back'));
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

    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pump();

    expect(backCount, 1);
    expect(backToHomeCount, 0);
  });
}
