import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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

  String backgroundAsset(WidgetTester tester) => (tester.widget<Image>(find.byType(Image)).image as AssetImage).assetName;

  Future<void> tapAction(WidgetTester tester, String label) async {
    final action = find.text(label);
    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
  }

  testWidgets('Next advances through all slides, headline changes each time', (tester) async {
    await tester.binding.setSurfaceSize(const Size(403, 881));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(wrap(() {}));
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.bySemanticsLabel('Everything You Need, One Tap Away'), findsOneWidget);
    expect(backgroundAsset(tester), 'assets/onboarding/student-services.jpg');

    await tapAction(tester, 'Next');
    expect(find.bySemanticsLabel('Skip the Guesswork'), findsOneWidget);
    expect(backgroundAsset(tester), 'assets/onboarding/queue-tracking.jpg');

    await tapAction(tester, 'Next');
    expect(find.bySemanticsLabel('Points That Pay Off'), findsOneWidget);
    expect(backgroundAsset(tester), 'assets/onboarding/rewards.jpg');

    // Last slide's primary button reads "Get Started", not "Next".
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Next'), findsNothing);
  });

  testWidgets('Get Started on the last slide calls onDone', (tester) async {
    var done = false;
    await tester.pumpWidget(wrap(() => done = true));
    await tester.pump(const Duration(milliseconds: 450));

    await tapAction(tester, 'Next');
    await tapAction(tester, 'Next');

    expect(done, false);
    await tapAction(tester, 'Get Started');
    expect(done, true);
  });

  testWidgets('Skip remains reachable above the safe area on a short phone', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 34);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    var done = false;
    await tester.pumpWidget(wrap(() => done = true));
    await tester.pump(const Duration(milliseconds: 450));

    final skip = find.text('Skip for now');
    await tester.ensureVisible(skip);
    await tester.pump();
    expect(tester.getBottomLeft(skip).dy, lessThanOrEqualTo(568 - 34));
    await tester.tap(skip);
    await tester.pump();
    expect(done, true);
  });
}
