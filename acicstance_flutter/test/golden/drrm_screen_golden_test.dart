import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/screens/drrm_screen.dart';
import 'package:acicstance_flutter/state/toast_store.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';

/// Visual-parity golden for DRRM-Related Assistance against
/// acicstance-app's captured reference for `#drrmView` (itself sourced from
/// INDEX.HTML).
void main() {
  Widget wrap(ThemeMode2 mode) {
    final theme = AppTheme.forMode(mode);

    return ChangeNotifierProvider(
      create: (_) => ToastStore(),
      child: MaterialApp(
        theme: theme.toThemeData(),
        home: AppThemeScope(
          theme: theme,
          child: DrrmScreen(fromHome: false, onBack: () {}, onBackToHome: () {}),
        ),
      ),
    );
  }

  testWidgets('DrrmScreen matches its settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light));
    await tester.pumpAndSettle();

    await expectLater(find.byType(DrrmScreen), matchesGoldenFile('drrm_light.png'));
  });

  testWidgets('DrrmScreen matches its settled state in dark mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.dark));
    await tester.pumpAndSettle();

    await expectLater(find.byType(DrrmScreen), matchesGoldenFile('drrm_dark.png'));
  });
}
