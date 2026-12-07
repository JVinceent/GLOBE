import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/screens/splash_screen.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';

void main() {
  for (final mode in ThemeMode2.values) {
    testWidgets('SplashScreen is white with the brand mark in ${mode.name} mode', (tester) async {
      final theme = AppTheme.forMode(mode);
      await tester.pumpWidget(MaterialApp(theme: theme.toThemeData(), home: SplashScreen(onDone: () {})));

      await tester.runAsync(() async {
        final logo = find.byType(Image);
        await precacheImage(tester.widget<Image>(logo).image, tester.element(logo));
      });
      await tester.pump();

      await expectLater(find.byType(SplashScreen), matchesGoldenFile('splash_screen_${mode.name}.png'));
    });
  }

  testWidgets('SplashScreen begins the handoff after its first frame', (tester) async {
    var doneCount = 0;
    await tester.pumpWidget(MaterialApp(home: SplashScreen(onDone: () => doneCount++)));

    expect(doneCount, 1);
    await tester.pump(const Duration(seconds: 4));
    expect(doneCount, 1);
  });
}
