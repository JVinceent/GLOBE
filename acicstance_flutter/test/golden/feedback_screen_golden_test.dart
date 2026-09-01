import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/screens/feedback_screen.dart';
import 'package:acicstance_flutter/state/toast_store.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';

/// Visual-parity golden for Feedback & Referral against INDEX.HTML's
/// captured reference for `#feedbackView` (itself sourced from INDEX.HTML,
/// since acicstance-app's own FeedbackScreen never left placeholder).
void main() {
  Widget wrap(ThemeMode2 mode) {
    final theme = AppTheme.forMode(mode);

    return ChangeNotifierProvider(
      create: (_) => ToastStore(),
      child: MaterialApp(
        theme: theme.toThemeData(),
        home: AppThemeScope(theme: theme, child: FeedbackScreen(onBack: () {})),
      ),
    );
  }

  testWidgets('FeedbackScreen matches its settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light));
    await tester.pumpAndSettle();

    await expectLater(find.byType(FeedbackScreen), matchesGoldenFile('feedback_light.png'));
  });

  testWidgets('FeedbackScreen matches its settled state in dark mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.dark));
    await tester.pumpAndSettle();

    await expectLater(find.byType(FeedbackScreen), matchesGoldenFile('feedback_dark.png'));
  });
}
