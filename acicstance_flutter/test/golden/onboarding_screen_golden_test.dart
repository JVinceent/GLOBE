import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/screens/onboarding_screen.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';

/// Captures the settled first onboarding slide in both themes.
void main() {
  Future<void> pumpOnboarding(WidgetTester tester, ThemeMode2 mode) async {
    await tester.binding.setSurfaceSize(const Size(403, 881));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final theme = AppTheme.forMode(mode);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme.toThemeData(),
        home: AppThemeScope(theme: theme, child: OnboardingScreen(onDone: () {})),
      ),
    );
    await tester.runAsync(() async {
      final image = find.byType(Image);
      await precacheImage(tester.widget<Image>(image).image, tester.element(image));
    });
    // Settle the 400ms per-slide entrance tween.
    await tester.pump(const Duration(milliseconds: 450));
  }

  testWidgets('OnboardingScreen matches slide 0 in light mode', (tester) async {
    await pumpOnboarding(tester, ThemeMode2.light);
    await expectLater(find.byType(OnboardingScreen), matchesGoldenFile('onboarding_screen_light.png'));
  });

  testWidgets('OnboardingScreen matches slide 0 in dark mode', (tester) async {
    await pumpOnboarding(tester, ThemeMode2.dark);
    await expectLater(find.byType(OnboardingScreen), matchesGoldenFile('onboarding_screen_dark.png'));
  });
}
