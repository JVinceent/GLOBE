import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/screens/services_directory_screen.dart';
import 'package:acicstance_flutter/state/toast_store.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';

/// Visual-parity golden for Services Directory against acicstance-app's
/// `app/testing/references/servicesDirectory.png` (itself captured from
/// INDEX.HTML's `#servicesDirectoryView`).
void main() {
  Widget wrap(ThemeMode2 mode) {
    final theme = AppTheme.forMode(mode);
    return ChangeNotifierProvider(
      create: (_) => ToastStore(),
      child: MaterialApp(
        theme: theme.toThemeData(),
        home: AppThemeScope(
          theme: theme,
          child: ServicesDirectoryScreen(onBack: () {}),
        ),
      ),
    );
  }

  testWidgets('ServicesDirectoryScreen matches its settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light));
    await tester.pumpAndSettle();

    await expectLater(find.byType(ServicesDirectoryScreen), matchesGoldenFile('services_directory_screen_light.png'));
  });

  testWidgets('ServicesDirectoryScreen matches its settled state in dark mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.dark));
    await tester.pumpAndSettle();

    await expectLater(find.byType(ServicesDirectoryScreen), matchesGoldenFile('services_directory_screen_dark.png'));
  });
}
