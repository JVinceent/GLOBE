import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/screens/school_supplies_screen.dart';
import 'package:acicstance_flutter/state/toast_store.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';
import '../helpers/test_app.dart';

/// Visual-parity golden for School Supplies against acicstance-app's
/// captured reference for `#schoolSuppliesView` (itself sourced from
/// INDEX.HTML). Three states: the default Granting mode with an empty cart
/// (light + dark), and Granting with one item added (light) — showing the
/// Selected Items card's non-empty state.
void main() {
  Widget wrap(ThemeMode2 mode) {
    final theme = AppTheme.forMode(mode);

    return ChangeNotifierProvider(
      create: (_) => ToastStore(),
      child: MaterialApp(
        theme: theme.toThemeData(),
        home: AppThemeScope(
          theme: theme,
          child: SchoolSuppliesScreen(onBack: () {}),
        ),
      ),
    );
  }

  testWidgets('SchoolSuppliesScreen (empty cart) matches its settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light));
    await tester.pumpAndSettle();

    await expectLater(find.byType(SchoolSuppliesScreen), matchesGoldenFile('school_supplies_empty_light.png'));
  });

  testWidgets('SchoolSuppliesScreen (empty cart) matches its settled state in dark mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.dark));
    await tester.pumpAndSettle();

    await expectLater(find.byType(SchoolSuppliesScreen), matchesGoldenFile('school_supplies_empty_dark.png'));
  });

  testWidgets('SchoolSuppliesScreen (one item added) matches its settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light));
    await tester.pumpAndSettle();

    await tester.tap(checkboxFor('Ballpen'));
    await tester.pumpAndSettle();

    await expectLater(find.byType(SchoolSuppliesScreen), matchesGoldenFile('school_supplies_added_light.png'));
  });
}
