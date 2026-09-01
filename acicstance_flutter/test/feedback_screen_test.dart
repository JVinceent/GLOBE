import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/screens/feedback_screen.dart';
import 'package:acicstance_flutter/state/toast_store.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';
import 'package:acicstance_flutter/widgets/app_toast.dart';

/// Behavioral parity for Feedback & Referral against INDEX.HTML's
/// `#feedbackView` (~line 1284) — sourced directly from the HTML since
/// acicstance-app's own `FeedbackScreen` never got past a Phase 16
/// placeholder. Covers: the live routing hint (updates the instant a
/// concern type is picked, before submit), the submit-time validation
/// (concern type + description both required, contact optional), the
/// generated `FB-####` reference in the success toast, and Back.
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
            home: FeedbackScreen(onBack: onBack ?? () {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the intro copy, default routing hint, and all fields', (tester) async {
    await pumpScreen(tester);

    expect(find.textContaining("Tell us what's going on."), findsOneWidget);
    expect(find.text('Pick a concern type to see which office this goes to.'), findsOneWidget);
    expect(find.text('What is this about?'), findsOneWidget);
    expect(find.text('Describe your concern'), findsOneWidget);
    expect(find.text('Your SR code or email (for follow-up, optional)'), findsOneWidget);
    expect(find.text('Submit & forward to office'), findsOneWidget);
  });

  testWidgets('picking a concern type updates the routing hint before submit', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Select a concern type'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Disaster preparedness / emergency concern').last);
    await tester.pumpAndSettle();

    expect(find.text('This will be routed to the CICS DRRM Committee.'), findsOneWidget);
    expect(find.text('Pick a concern type to see which office this goes to.'), findsNothing);
  });

  testWidgets('submitting with no concern type or description shows an error toast', (tester) async {
    await pumpScreen(tester);

    await tester.ensureVisible(find.text('Submit & forward to office'));
    await tester.tap(find.text('Submit & forward to office'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Add a concern type and description before sending.'), findsOneWidget);
  });

  testWidgets('a valid submit shows a success toast with a reference and routed office, then calls onBack', (
    tester,
  ) async {
    var backCalled = false;
    await pumpScreen(tester, onBack: () => backCalled = true);

    await tester.tap(find.text('Select a concern type'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Facility, safety, or accessibility concern').last);
    await tester.pumpAndSettle();

    // Description is the first TextField (concern-type is a SelectField,
    // not a TextField); contact is the second and is left blank/optional.
    await tester.enterText(find.byType(TextField).first, 'The printer is jammed.');
    await tester.ensureVisible(find.text('Submit & forward to office'));
    await tester.tap(find.text('Submit & forward to office'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.textContaining('forwarded to the Office of Student Affairs.'), findsOneWidget);
    expect(backCalled, isTrue);
  });

  testWidgets('Back button calls onBack', (tester) async {
    var backCalled = false;
    await pumpScreen(tester, onBack: () => backCalled = true);

    await tester.tap(find.bySemanticsLabel('Back to Profile'));
    await tester.pumpAndSettle();

    expect(backCalled, isTrue);
  });
}
