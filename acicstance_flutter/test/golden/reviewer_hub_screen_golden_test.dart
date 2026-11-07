import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/screens/reviewer_hub_screen.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';

import '../helpers/test_app.dart';

/// Visual-parity golden for Reviewer Hub against acicstance-app's captured
/// reference for `#reviewerHubView` (itself sourced from INDEX.HTML). Two
/// states: the default empty cart (light + dark), and one item added
/// (light) — showing the per-item 'Borrow' verb and '✓ Borrowed' label.
void main() {
  Widget wrap(ThemeMode2 mode) => testApp(
    ReviewerHubScreen(fromHome: false, onBack: () {}, onBackToHome: () {}),
    mode: mode,
    withToast: false,
  );

  testWidgets('ReviewerHubScreen (empty cart) matches its settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light));
    await tester.pumpAndSettle();

    await expectLater(find.byType(ReviewerHubScreen), matchesGoldenFile('reviewer_hub_empty_light.png'));
  });

  testWidgets('ReviewerHubScreen (empty cart) matches its settled state in dark mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.dark));
    await tester.pumpAndSettle();

    await expectLater(find.byType(ReviewerHubScreen), matchesGoldenFile('reviewer_hub_empty_dark.png'));
  });

  testWidgets('ReviewerHubScreen (one item added) matches its settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light));
    await tester.pumpAndSettle();

    await tester.tap(checkboxFor('Subject Reviewers'));
    await tester.pumpAndSettle();

    await expectLater(find.byType(ReviewerHubScreen), matchesGoldenFile('reviewer_hub_added_light.png'));
  });
}
