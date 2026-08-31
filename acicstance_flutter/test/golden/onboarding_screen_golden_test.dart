import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/screens/onboarding_screen.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';

/// Visual-parity golden for Onboarding against acicstance-app's
/// `app/testing/references/onboarding-0.png` (itself captured from
/// INDEX.HTML's `#onboardingView`, slide 0). Captures the settled (post
/// entrance-tween) first slide.
void main() {
  Future<void> pumpOnboarding(WidgetTester tester, ThemeMode2 mode) async {
    final theme = AppTheme.forMode(mode);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme.toThemeData(),
        home: AppThemeScope(theme: theme, child: OnboardingScreen(onDone: () {})),
      ),
    );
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
