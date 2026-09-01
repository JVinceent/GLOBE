import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/screens/reviewer_hub_screen.dart';
import 'package:acicstance_flutter/state/toast_store.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';
import 'package:acicstance_flutter/widgets/app_toast.dart';

/// Behavioral parity for Reviewer Hub against acicstance-app's
/// `app/screens/ReviewerHub.tsx`: per-item action verbs ('Borrow' for
/// physical materials, 'Receive' for the one digital item) and matching
/// added-labels ('✓ Borrowed' / '✓ Received'), the "resource type(s)" /
/// "the CICS help desk will process this shortly" toast wording (distinct
/// from Hygiene/School Supplies' "item type(s)" / "pick up at the CICS help
/// desk"), the same `fromHome`-driven back target as Hygiene, and the
/// plain, static "Back" semantic label (no destination noun, unlike
/// Hygiene's "Back to Inventory") — preserved exactly as the source does.
void main() {
  Future<void> pumpScreen(
    WidgetTester tester, {
    bool fromHome = false,
    VoidCallback? onBack,
    VoidCallback? onBackToHome,
  }) async {
    final theme = AppTheme.forMode(ThemeMode2.light);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ToastStore(),
        child: AppThemeScope(
          theme: theme,
          child: MaterialApp(
            theme: theme.toThemeData(),
            builder: (context, child) => Stack(children: [?child, const AppToast()]),
            home: ReviewerHubScreen(
              fromHome: fromHome,
              onBack: onBack ?? () {},
              onBackToHome: onBackToHome ?? () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('lists every rhItems entry, each with the Borrow verb except the digital item', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Subject Reviewers'), findsOneWidget);
    expect(find.text('Recorded Lecture Access Codes / Links'), findsOneWidget);
    // 4 in-stock physical items use 'Borrow'; Modules is out of stock
    // (shows 'Unavailable' instead) even though it's also a Borrow item.
    expect(find.text('Borrow'), findsNWidgets(4));
    expect(find.text('Receive'), findsOneWidget);
  });

  testWidgets('the out-of-stock item (Modules) shows Unavailable, not its Borrow verb', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Out of stock'), findsOneWidget);
    expect(find.text('Unavailable'), findsOneWidget);
  });

  testWidgets('adding a physical item shows the ✓ Borrowed label', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Borrow').first);
    await tester.pumpAndSettle();

    expect(find.text('✓ Borrowed'), findsOneWidget);
  });

  testWidgets('adding the digital item shows the ✓ Received label', (tester) async {
    await pumpScreen(tester);

    await tester.ensureVisible(find.text('Receive'));
    await tester.tap(find.text('Receive'));
    await tester.pumpAndSettle();

    expect(find.text('✓ Received'), findsOneWidget);
  });

  testWidgets('Continue shows the resource-type toast wording, distinct from Hygiene', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Borrow').first);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Continue to Borrow →'));
    await tester.tap(find.text('Continue to Borrow →'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(
      find.text('Request sent for 1 resource type — the CICS help desk will process this shortly.'),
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
