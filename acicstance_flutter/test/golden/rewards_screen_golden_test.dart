import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/screens/rewards_screen.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';
import '../helpers/test_app.dart';

/// Visual-parity golden for Rewards against acicstance-app's
/// `app/testing/references/rewards.png` (itself captured from INDEX.HTML's
/// `#rewardsView`). Captures the settled (post entrance-tween) state.
void main() {
  Widget wrap(ThemeMode2 mode) => testApp(const RewardsScreen(), mode: mode);

  testWidgets('RewardsScreen matches the settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light));
    await precacheTabHeaderLogo(tester);
    // pumpAndSettle — Reveal's tweens start from inside a Future.delayed
    // callback; see home_screen_golden_test.dart's doc comment for why a
    // single fixed-duration pump doesn't settle them.
    await tester.pumpAndSettle();

    await expectLater(find.byType(RewardsScreen), matchesGoldenFile('rewards_screen_light.png'));
  });

  testWidgets('RewardsScreen matches the settled state in dark mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.dark));
    await precacheTabHeaderLogo(tester);
    await tester.pumpAndSettle();

    await expectLater(find.byType(RewardsScreen), matchesGoldenFile('rewards_screen_dark.png'));
  });
}
