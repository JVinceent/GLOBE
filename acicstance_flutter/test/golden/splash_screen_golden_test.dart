import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/screens/splash_screen.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';

/// Visual-parity golden for Splash against acicstance-app's
/// `app/testing/references/splash.png` (itself captured from INDEX.HTML's
/// `.splash-screen` — see testing/README.md for the compare pipeline). This
/// captures the tile in its settled, fully-visible state (matching the
/// reference, which is taken ~150ms after load — well past the 500ms tile-in
/// tween's midpoint but before any meaningful fade), not a mid-animation
/// frame.
void main() {
  testWidgets('SplashScreen matches the settled-tile state', (tester) async {
    final theme = AppTheme.forMode(ThemeMode2.light);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme.toThemeData(),
        home: AppThemeScope(theme: theme, child: SplashScreen(onDone: () {})),
      ),
    );

    // precacheImage forces the logo asset to fully decode and register a
    // frame — Image.asset's own decode is async and isn't reliably flushed
    // by a fixed number of pumps in a golden test.
    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/brand/logo-mark-white.png'),
        tester.element(find.byType(SplashScreen)),
      );
    });

    // Advance past the 500ms tile-in tween, well before the 3000ms hold ends.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(Duration.zero);

    await expectLater(
      find.byType(SplashScreen),
      matchesGoldenFile('splash_screen_light.png'),
    );
  });

  testWidgets('SplashScreen matches the settled-tile state in dark mode', (tester) async {
    final theme = AppTheme.forMode(ThemeMode2.dark);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme.toThemeData(),
        home: AppThemeScope(theme: theme, child: SplashScreen(onDone: () {})),
      ),
    );

    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/brand/logo-mark-white.png'),
        tester.element(find.byType(SplashScreen)),
      );
    });

    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(Duration.zero);

    await expectLater(
      find.byType(SplashScreen),
      matchesGoldenFile('splash_screen_dark.png'),
    );
  });

  testWidgets('SplashScreen calls onDone once after hold+exit', (tester) async {
    var doneCount = 0;
    final theme = AppTheme.forMode(ThemeMode2.light);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme.toThemeData(),
        home: AppThemeScope(theme: theme, child: SplashScreen(onDone: () => doneCount++)),
      ),
    );

    // Pump strictly past the 3450ms hold+exit duration — a pump for exactly
    // the controller's duration lands on its last frame, not the completed
    // status callback one tick later.
    await tester.pump(const Duration(milliseconds: 3500));
    expect(doneCount, 1);

    // No duplicate calls on further pumps.
    await tester.pump(const Duration(milliseconds: 500));
    expect(doneCount, 1);
  });
}
