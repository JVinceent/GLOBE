import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/screens/auth_screen.dart';
import 'package:acicstance_flutter/state/auth_store.dart';
import 'package:acicstance_flutter/state/toast_store.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';
import 'package:acicstance_flutter/data/fixture/fixture_auth_repository.dart';

/// Visual-parity golden for Auth against acicstance-app's
/// `app/testing/references/auth.png` (itself captured from INDEX.HTML's
/// `#authView`). Captures the default Log In tab, matching the reference's
/// initial state.
void main() {
  Future<void> pumpAuth(WidgetTester tester, ThemeMode2 mode) async {
    final theme = AppTheme.forMode(mode);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthStore(FixtureAuthRepository())),
          ChangeNotifierProvider(create: (_) => ToastStore()),
        ],
        child: MaterialApp(
          theme: theme.toThemeData(),
          home: AppThemeScope(theme: theme, child: AuthScreen(onDone: () {})),
        ),
      ),
    );
    await tester.runAsync(() async {
      await precacheImage(const AssetImage('assets/brand/logo-mark.png'), tester.element(find.byType(AuthScreen)));
    });
    await tester.pump(Duration.zero);
  }

  testWidgets('AuthScreen matches the Log In tab in light mode', (tester) async {
    await pumpAuth(tester, ThemeMode2.light);
    await expectLater(find.byType(AuthScreen), matchesGoldenFile('auth_screen_light.png'));
  });

  testWidgets('AuthScreen matches the Log In tab in dark mode', (tester) async {
    await pumpAuth(tester, ThemeMode2.dark);
    await expectLater(find.byType(AuthScreen), matchesGoldenFile('auth_screen_dark.png'));
  });
}
