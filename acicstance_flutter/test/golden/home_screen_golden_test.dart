import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/screens/home_screen.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';

/// Visual-parity golden for Home against acicstance-app's
/// `app/testing/references/home.png` (itself captured from INDEX.HTML's
/// `#homeView`). Captures the settled (post entrance-tween) state.
void main() {
  Widget wrap(ThemeMode2 mode) {
    final theme = AppTheme.forMode(mode);
    return MaterialApp(
      theme: theme.toThemeData(),
      home: AppThemeScope(
        theme: theme,
        child: HomeScreen(
          onGoToRewards: () {},
          onGoToInventory: () {},
          onGoToFaqs: () {},
          onGoToServicesDirectory: () {},
          onOpenService: (_) {},
          onOpenEvent: (_) {},
          onGoToEventsList: () {},
        ),
      ),
    );
  }

  testWidgets('HomeScreen matches the settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light));
    // pumpAndSettle (not a single fixed-duration pump) — each Reveal starts
    // its 420ms tween from inside a Future.delayed(stagger) callback, and a
    // single pump(duration) only processes one frame after advancing the
    // clock, which isn't enough for a timer-triggered animation to actually
    // run. Safe here (unlike Ambient) since Reveal's animations are
    // one-shot, not infinite loops.
    await tester.pumpAndSettle();
    // The carousel's photo-backed cards (ServiceCard's `Image.asset`) decode
    // via the real dart:ui codec, which TestWidgetsFlutterBinding's
    // fake-async clock never advances — pumpAndSettle alone leaves them
    // unpainted. A short runAsync delay lets the real event loop tick so
    // the decode completes, then one more (fake-clock) pump paints it.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();

    await expectLater(find.byType(HomeScreen), matchesGoldenFile('home_screen_light.png'));
  });

  testWidgets('HomeScreen matches the settled state in dark mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.dark));
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();

    await expectLater(find.byType(HomeScreen), matchesGoldenFile('home_screen_dark.png'));
  });
}
