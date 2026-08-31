import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/data/fixtures/transactions.dart' as transactions_fixture;
import 'package:acicstance_flutter/screens/inbox_screen.dart';
import 'package:acicstance_flutter/state/toast_store.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';
import 'package:acicstance_flutter/widgets/app_toast.dart';

/// Behavioral parity for Inbox against acicstance-app's
/// `app/screens/Inbox.tsx` and `inbox/TransactionHistory.tsx`: the "View
/// all" toggle reveals txMore and its label swaps to "Show less ", and "Add
/// Transaction" shows the documented stub toast rather than doing anything
/// real (Migration.md Phase 5: no live queue backend).
///
/// Note: `txDefault.first.name` and `txMore.first.name` are both "Free
/// Printing" in the fixture data — tests below use each transaction's `id`
/// (unique) rather than `name` to tell entries apart.
void main() {
  Future<void> pumpInbox(WidgetTester tester, {bool withToast = false}) async {
    final theme = AppTheme.forMode(ThemeMode2.light);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ToastStore(),
        // AppThemeScope wraps the WHOLE MaterialApp (matching main.dart),
        // not just `home:` — otherwise AppToast, injected by `builder`
        // above `home:` in the tree, has no AppThemeScope ancestor.
        child: AppThemeScope(
          theme: theme,
          child: MaterialApp(
            theme: theme.toThemeData(),
            // AppToast is normally mounted once at the app root via
            // MaterialApp.router's builder (see main.dart) — reproduced
            // here only for the one test that needs to assert on toast text.
            builder: withToast ? (context, child) => Stack(children: [?child, const AppToast()]) : null,
            home: const InboxScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('txDefault items are visible, txMore items are not, before expanding', (tester) async {
    await pumpInbox(tester);

    expect(find.text(transactions_fixture.txDefault.first.id), findsOneWidget);
    expect(find.text(transactions_fixture.txMore.first.id), findsNothing);
    expect(find.text('View all '), findsOneWidget);
  });

  testWidgets('"View all" reveals txMore and swaps label to "Show less "', (tester) async {
    await pumpInbox(tester);

    await tester.tap(find.text('View all '));
    await tester.pumpAndSettle();

    expect(find.text(transactions_fixture.txMore.first.id), findsOneWidget);
    expect(find.text('Show less '), findsOneWidget);
    expect(find.text('View all '), findsNothing);
  });

  testWidgets('"Add Transaction" shows the documented stub toast', (tester) async {
    await pumpInbox(tester, withToast: true);

    await tester.tap(find.text('Add Transaction'));
    await tester.pump();
    // Advance partway into AppToast's ~320ms enter tween — at exactly t=0
    // (opacity 0) the widget collapses to SizedBox.shrink(), so the text
    // isn't findable until some real time has elapsed. Not pumpAndSettle:
    // that would run out the full ~2s show+hide cycle and the toast would
    // already be gone again by the time it "settles".
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Add Transaction — this screen isn’t built yet.'), findsOneWidget);
  });

  testWidgets('Now Serving shows the fixture ticket numbers verbatim', (tester) async {
    await pumpInbox(tester);

    expect(find.text(transactions_fixture.queueTicket.nowServingNumber), findsOneWidget);
    // findRichText — the ticket number lives in one TextSpan of a larger
    // RichText ("Your ticket is <bold>#...</bold> — N ahead"), which
    // find.textContaining doesn't search inside by default.
    expect(
      find.textContaining(transactions_fixture.queueTicket.myTicketNumber, findRichText: true),
      findsOneWidget,
    );
  });
}
