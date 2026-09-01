import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/screens/printing_screen.dart';
import 'package:acicstance_flutter/state/toast_store.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';

/// Visual-parity golden for Free Printing against acicstance-app's captured
/// reference for `#printingView` (itself sourced from INDEX.HTML). Two
/// states: the default collapsed settings summary (light + dark), and the
/// expanded settings editor (light) — the source's own "two
/// mutually-exclusive states" comment on `.print-settings-card`.
void main() {
  Widget wrap(ThemeMode2 mode) {
    final theme = AppTheme.forMode(mode);

    return ChangeNotifierProvider(
      create: (_) => ToastStore(),
      child: MaterialApp(
        theme: theme.toThemeData(),
        home: AppThemeScope(
          theme: theme,
          child: PrintingScreen(onBack: () {}),
        ),
      ),
    );
  }

  testWidgets('PrintingScreen (collapsed settings) matches its settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light));
    await tester.pumpAndSettle();

    await expectLater(find.byType(PrintingScreen), matchesGoldenFile('printing_screen_collapsed_light.png'));
  });

  testWidgets('PrintingScreen (collapsed settings) matches its settled state in dark mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.dark));
    await tester.pumpAndSettle();

    await expectLater(find.byType(PrintingScreen), matchesGoldenFile('printing_screen_collapsed_dark.png'));
  });

  testWidgets('PrintingScreen (expanded settings editor) matches its settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Edit print settings'));
    await tester.pumpAndSettle();

    await expectLater(find.byType(PrintingScreen), matchesGoldenFile('printing_screen_expanded_light.png'));
  });
}
