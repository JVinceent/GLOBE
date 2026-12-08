import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/screens/feedback_screen.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';

import 'helpers/test_app.dart' show tapDialogAction;

/// Behavioral parity for Feedback & Referral against INDEX.HTML's
/// `#feedbackView` (~line 1284) — sourced directly from the HTML since
/// acicstance-app's own `FeedbackScreen` never got past a Phase 16
/// placeholder. Covers: the live routing hint (updates the instant a
/// concern type is picked, before submit), the submit-time validation
/// (concern type + description both required, contact optional), the
/// generated `FB-####` reference in the result dialog, and Back.
void main() {
  Future<void> pumpScreen(WidgetTester tester, {VoidCallback? onBack}) async {
    final theme = AppTheme.forMode(ThemeMode2.light);

    await tester.pumpWidget(
      AppThemeScope(
        theme: theme,
        child: MaterialApp(theme: theme.toThemeData(), home: FeedbackScreen(onBack: onBack ?? () {})),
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

  testWidgets('submitting with no concern type or description shows an error dialog', (tester) async {
    await pumpScreen(tester);

    await tester.ensureVisible(find.text('Submit & forward to office'));
    await tester.tap(find.text('Submit & forward to office'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Select a concern type and enter a description before continuing.'), findsOneWidget);
  });

  testWidgets('a valid submit shows a result dialog with a reference and routed office, then calls onBack', (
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

    expect(backCalled, isFalse);
    await tapDialogAction(tester, 'Create preview');
    expect(find.textContaining(RegExp(r'Reference FB-\d{4}\. The selected office is the Office of Student Affairs\.')), findsOneWidget);
    await tapDialogAction(tester, 'Done');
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
