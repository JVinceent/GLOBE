import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/screens/faqs_screen.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';

/// Visual-parity golden for FAQs against acicstance-app's captured
/// reference for `#faqsView` (itself sourced from INDEX.HTML). Two states:
/// all rows collapsed (light + dark), and the first row expanded (light) —
/// showing the accordion's answer-revealed state.
void main() {
  Widget wrap(ThemeMode2 mode) {
    final theme = AppTheme.forMode(mode);

    return MaterialApp(
      theme: theme.toThemeData(),
      home: AppThemeScope(theme: theme, child: FaqsScreen(onBack: () {})),
    );
  }

  testWidgets('FaqsScreen (collapsed) matches its settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light));
    await tester.pumpAndSettle();

    await expectLater(find.byType(FaqsScreen), matchesGoldenFile('faqs_collapsed_light.png'));
  });

  testWidgets('FaqsScreen (collapsed) matches its settled state in dark mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.dark));
    await tester.pumpAndSettle();

    await expectLater(find.byType(FaqsScreen), matchesGoldenFile('faqs_collapsed_dark.png'));
  });

  testWidgets('FaqsScreen (first row expanded) matches its settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(GestureDetector).first);
    await tester.pumpAndSettle();

    await expectLater(find.byType(FaqsScreen), matchesGoldenFile('faqs_expanded_light.png'));
  });
}
