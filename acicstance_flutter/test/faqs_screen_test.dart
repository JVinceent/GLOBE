import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/data/fixtures/faqs.dart' as faqs_fixture;
import 'package:acicstance_flutter/screens/faqs_screen.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';

/// Behavioral parity for FAQs against acicstance-app's
/// `app/screens/Faqs.tsx`: every question renders, each accordion row opens
/// and closes independently of its siblings (opening one never closes
/// another — unlike a single-open-at-a-time accordion), and the Back
/// button always calls the "go to Home" callback (single entry point, no
/// `fromHome` branch needed here).
void main() {
  Future<void> pumpScreen(WidgetTester tester, {VoidCallback? onBack}) async {
    final theme = AppTheme.forMode(ThemeMode2.light);

    await tester.pumpWidget(
      AppThemeScope(
        theme: theme,
        child: MaterialApp(
          theme: theme.toThemeData(),
          home: FaqsScreen(onBack: onBack ?? () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('lists every FAQ question, with all answers collapsed by default', (tester) async {
    await pumpScreen(tester);

    for (final faq in faqs_fixture.faqs) {
      expect(find.text(faq.q), findsOneWidget);
      expect(find.text(faq.a), findsNothing);
    }
  });

  testWidgets('tapping a question reveals its answer', (tester) async {
    await pumpScreen(tester);

    final first = faqs_fixture.faqs.first;
    await tester.tap(find.text(first.q));
    await tester.pumpAndSettle();

    expect(find.text(first.a), findsOneWidget);
  });

  testWidgets('tapping an open question again collapses it', (tester) async {
    await pumpScreen(tester);

    final first = faqs_fixture.faqs.first;
    await tester.tap(find.text(first.q));
    await tester.pumpAndSettle();
    expect(find.text(first.a), findsOneWidget);

    await tester.tap(find.text(first.q));
    await tester.pumpAndSettle();
    expect(find.text(first.a), findsNothing);
  });

  testWidgets('opening one FAQ does not close a sibling that is already open', (tester) async {
    await pumpScreen(tester);

    final first = faqs_fixture.faqs[0];
    final second = faqs_fixture.faqs[1];

    await tester.tap(find.text(first.q));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(second.q));
    await tester.tap(find.text(second.q));
    await tester.pumpAndSettle();

    // Both stay open independently — no single-open-at-a-time behavior.
    expect(find.text(first.a), findsOneWidget);
    expect(find.text(second.a), findsOneWidget);
  });

  testWidgets('tapping the Back button calls onBack', (tester) async {
    var backCount = 0;
    await pumpScreen(tester, onBack: () => backCount++);

    await tester.tap(find.bySemanticsLabel('Back to Home'));
    await tester.pump();

    expect(backCount, 1);
  });
}
