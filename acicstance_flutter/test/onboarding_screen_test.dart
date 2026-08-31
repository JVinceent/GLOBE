import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/data/fixtures/onboarding.dart';
import 'package:acicstance_flutter/screens/onboarding_screen.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';

/// Behavioral parity for Onboarding against acicstance-app's
/// `app/screens/Onboarding.tsx`: Next advances through all 3 slides then
/// hands off on the last ("Get Started"); Skip hands off immediately from
/// any slide.
void main() {
  Widget wrap(VoidCallback onDone) {
    final theme = AppTheme.forMode(ThemeMode2.light);
    return MaterialApp(
      theme: theme.toThemeData(),
      home: AppThemeScope(theme: theme, child: OnboardingScreen(onDone: onDone)),
    );
  }

  testWidgets('Next advances through all slides, headline changes each time', (tester) async {
    await tester.pumpWidget(wrap(() {}));
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.text(onboardingSlides[0].headline), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text(onboardingSlides[1].headline), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text(onboardingSlides[2].headline), findsOneWidget);

    // Last slide's primary button reads "Get Started", not "Next".
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Next'), findsNothing);
  });

  testWidgets('Get Started on the last slide calls onDone', (tester) async {
    var done = false;
    await tester.pumpWidget(wrap(() => done = true));
    await tester.pump(const Duration(milliseconds: 450));

    await tester.tap(find.text('Next'));
    await tester.pump(const Duration(milliseconds: 450));
    await tester.tap(find.text('Next'));
    await tester.pump(const Duration(milliseconds: 450));

    expect(done, false);
    await tester.tap(find.text('Get Started'));
    await tester.pump();
    expect(done, true);
  });

  testWidgets('Skip for now calls onDone immediately from the first slide', (tester) async {
    var done = false;
    await tester.pumpWidget(wrap(() => done = true));
    await tester.pump(const Duration(milliseconds: 450));

    await tester.tap(find.text('Skip for now'));
    await tester.pump();
    expect(done, true);
  });
}
