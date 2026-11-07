import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/screens/hygiene_screen.dart';
import 'package:acicstance_flutter/state/toast_store.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';
import '../helpers/test_app.dart';

/// Visual-parity golden for Hygiene Essentials Granting against
/// acicstance-app's captured reference for `#hygieneGrantingView` (itself
/// sourced from INDEX.HTML). Two states: the default empty cart (light +
/// dark), and one item added (light) — showing the Selected Items card's
/// non-empty state.
void main() {
  Widget wrap(ThemeMode2 mode) {
    final theme = AppTheme.forMode(mode);

    return ChangeNotifierProvider(
      create: (_) => ToastStore(),
      child: MaterialApp(
        theme: theme.toThemeData(),
        home: AppThemeScope(
          theme: theme,
          child: HygieneScreen(fromHome: false, onBack: () {}, onBackToHome: () {}),
        ),
      ),
    );
  }

  testWidgets('HygieneScreen (empty cart) matches its settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light));
    await tester.pumpAndSettle();

    await expectLater(find.byType(HygieneScreen), matchesGoldenFile('hygiene_empty_light.png'));
  });

  testWidgets('HygieneScreen (empty cart) matches its settled state in dark mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.dark));
    await tester.pumpAndSettle();

    await expectLater(find.byType(HygieneScreen), matchesGoldenFile('hygiene_empty_dark.png'));
  });

  testWidgets('HygieneScreen (one item added) matches its settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light));
    await tester.pumpAndSettle();

    await tester.tap(checkboxFor('Sanitary Napkins'));
    await tester.pumpAndSettle();

    await expectLater(find.byType(HygieneScreen), matchesGoldenFile('hygiene_added_light.png'));
  });
}
