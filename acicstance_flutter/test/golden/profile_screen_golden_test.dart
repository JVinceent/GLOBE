import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/state/auth_store.dart';
import 'package:acicstance_flutter/state/theme_store.dart';
import 'package:acicstance_flutter/screens/profile_screen.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';
import 'package:acicstance_flutter/data/fixture/fixture_auth_repository.dart';

/// Visual-parity golden for Profile against acicstance-app's
/// `app/testing/references/profile.png` (itself captured from INDEX.HTML's
/// `#profileView`). Captures the settled (post entrance-tween), guest-state
/// (no signup performed) look — matching the source's own "Hello, Guest"
/// fallback.
void main() {
  Widget wrap(ThemeMode2 mode) {
    final theme = AppTheme.forMode(mode);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthStore(FixtureAuthRepository())),
        ChangeNotifierProvider(create: (_) => ThemeStore()),
      ],
      child: MaterialApp(
        theme: theme.toThemeData(),
        home: AppThemeScope(
          theme: theme,
          child: ProfileScreen(
            onGoToRewards: () {},
            onGoToInbox: () {},
            onGoToFeedback: () {},
            onLoggedOut: () {},
          ),
        ),
      ),
    );
  }

  testWidgets('ProfileScreen matches the settled state in light mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.light));
    // pumpAndSettle — Reveal's tweens start from inside a Future.delayed
    // callback; see home_screen_golden_test.dart's doc comment for why a
    // single fixed-duration pump doesn't settle them.
    await tester.pumpAndSettle();

    await expectLater(find.byType(ProfileScreen), matchesGoldenFile('profile_screen_light.png'));
  });

  testWidgets('ProfileScreen matches the settled state in dark mode', (tester) async {
    await tester.pumpWidget(wrap(ThemeMode2.dark));
    await tester.pumpAndSettle();

    await expectLater(find.byType(ProfileScreen), matchesGoldenFile('profile_screen_dark.png'));
  });
}
