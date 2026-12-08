import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/state/auth_store.dart';
import 'package:acicstance_flutter/state/theme_store.dart';
import 'package:acicstance_flutter/screens/profile_screen.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';
import 'package:acicstance_flutter/data/fixture/fixture_auth_repository.dart';
import 'package:acicstance_flutter/models/user.dart';

void main() {
  Widget wrap(ThemeMode2 mode, AuthStore auth) {
    final theme = AppTheme.forMode(mode);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => auth),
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
            onGoToReferrals: () {},
            onGoToPersonalDetails: () {},
            onGoToLinkedAccounts: () {},
            onLoggedOut: () {},
          ),
        ),
      ),
    );
  }

  Future<void> pumpProfile(WidgetTester tester, ThemeMode2 mode, {User? user}) async {
    await tester.binding.setSurfaceSize(const Size(403, 881));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final auth = AuthStore(FixtureAuthRepository(sessionUser: user));
    await auth.restore();
    await tester.pumpWidget(wrap(mode, auth));
    await tester.pumpAndSettle();
  }

  testWidgets('ProfileScreen shows the signed-in layout in light mode', (tester) async {
    await pumpProfile(
      tester,
      ThemeMode2.light,
      user: const User(name: 'Michael Cruz', sr: '24-01059', section: 'BSIT-3A', program: 'BSIT'),
    );
    await expectLater(find.byType(ProfileScreen), matchesGoldenFile('profile_screen_light.png'));
  });

  testWidgets('ProfileScreen shows the guest layout in dark mode', (tester) async {
    await pumpProfile(tester, ThemeMode2.dark);
    await expectLater(find.byType(ProfileScreen), matchesGoldenFile('profile_screen_dark.png'));
  });
}
