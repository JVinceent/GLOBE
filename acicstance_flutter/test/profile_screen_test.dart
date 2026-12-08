import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/screens/profile_screen.dart';
import 'package:acicstance_flutter/state/auth_store.dart';
import 'package:acicstance_flutter/state/theme_store.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';
import 'package:acicstance_flutter/widgets/app_toggle.dart';
import 'package:acicstance_flutter/data/fixture/fixture_auth_repository.dart';
import 'package:acicstance_flutter/models/user.dart';
import 'package:acicstance_flutter/screens/profile/shortcut_grid.dart';

import 'helpers/test_app.dart' show pumpDialog, tapDialogAction;

void main() {
  Future<void> pumpProfile(
    WidgetTester tester, {
    AuthStore? authStore,
    ThemeStore? themeStore,
    VoidCallback? onGoToRewards,
    VoidCallback? onGoToInbox,
    VoidCallback? onGoToReferrals,
    VoidCallback? onLoggedOut,
    VoidCallback? onGoToPersonalDetails,
    VoidCallback? onOpenOfficerConsole,

  }) async {
    final auth = authStore ?? AuthStore(FixtureAuthRepository());
    final themeStoreInstance = themeStore ?? ThemeStore();
    final theme = AppTheme.forMode(ThemeMode2.light);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider.value(value: themeStoreInstance),
        ],
        child: AppThemeScope(
          theme: theme,
          child: MaterialApp(
            theme: theme.toThemeData(),
            home: ProfileScreen(
              onGoToRewards: onGoToRewards ?? () {},
              onGoToInbox: onGoToInbox ?? () {},
              onGoToFeedback: () {},
              onGoToReferrals: onGoToReferrals ?? () {},
              onGoToPersonalDetails: onGoToPersonalDetails ?? () {},
              onGoToLinkedAccounts: () {},
              onLoggedOut: onLoggedOut ?? () {},
              onOpenOfficerConsole: onOpenOfficerConsole ?? () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Guest session (no signup) shows the "Hello, Guest" fallback', (tester) async {
    await pumpProfile(tester);

    expect(find.text('Hello, Guest'), findsOneWidget);
    expect(find.text('Log in to save your points and history'), findsOneWidget);
    expect(find.text('G'), findsOneWidget);
  });

  testWidgets('Signed-in student shows their full name, SR code, and section', (tester) async {
    final auth = AuthStore(FixtureAuthRepository());
    await auth.signup(const SignupInput(name: 'Michael Cruz', sr: 'SR-24-01059', section: 'BSIT-3A', program: 'BSIT', password: 'x'));

    await pumpProfile(tester, authStore: auth);

    expect(find.text('Michael Cruz'), findsOneWidget);
    expect(find.text('SR Code: SR-24-01059'), findsOneWidget);
    expect(find.text('Section: BSIT-3A'), findsOneWidget);
    expect(find.text('M'), findsOneWidget);
  });

  testWidgets('Profile fits a compact viewport and the three shortcuts use their existing actions', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final auth = AuthStore(FixtureAuthRepository(sessionUser: const User(
      name: 'Mariana Isabel Santos de los Reyes',
      sr: '22-12346',
      section: 'CS 3103',
    )));
    await auth.restore();
    final opened = <String>[];
    await pumpProfile(
      tester,
      authStore: auth,
      onGoToInbox: () => opened.add('transactions'),
      onGoToRewards: () => opened.add('rewards'),
      onGoToReferrals: () => opened.add('referrals'),
    );

    expect(find.text('Mariana Isabel Santos de los Reyes'), findsOneWidget);
    expect(find.text('Section: CS 3103'), findsOneWidget);
    expect(tester.takeException(), isNull);
    Finder shortcut(String label) => find.descendant(of: find.byType(ShortcutGrid), matching: find.text(label));
    for (final label in ['Transactions', 'Rewards', 'Referrals']) {
      await tester.ensureVisible(shortcut(label));
      await tester.tap(shortcut(label));
    }
    expect(opened, ['transactions', 'rewards', 'referrals']);
  });

  testWidgets('Toggling "Dark mode" flips the real ThemeStore', (tester) async {
    final themeStore = ThemeStore();
    await pumpProfile(tester, themeStore: themeStore);

    expect(themeStore.mode, ThemeMode2.light);
    expect(find.text('Using the light theme'), findsOneWidget);

    // Tap the AppToggle itself, not the "Dark mode" row text — unlike the
    // other profile rows, the Dark Mode row has no onPressed of its own
    // (only `trailing`), matching the source's Toggle being its own
    // Pressable, separate from the row. Profile is also a long scrolling
    // screen, so scroll the toggle into view first (below the default
    // 800x600 test viewport's fold).
    await tester.ensureVisible(find.byType(AppToggle).first);
    await tester.tap(find.byType(AppToggle).first);
    await tester.pumpAndSettle();

    expect(themeStore.mode, ThemeMode2.dark);
  });

  testWidgets('"Log out" clears currentUser and calls onLoggedOut', (tester) async {
    final auth = AuthStore(FixtureAuthRepository());
    auth.continueAsGuest();
    var loggedOut = false;

    await pumpProfile(tester, authStore: auth, onLoggedOut: () => loggedOut = true);

    // "Log out" is the last row, well below the default test viewport's
    // fold — see the "Dark mode" test above for why ensureVisible is needed.
    await tester.ensureVisible(find.text('Log out'));
    await tester.tap(find.text('Log out'));
    await pumpDialog(tester);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Cancel'));
    await pumpDialog(tester);
    expect(auth.currentUser?.guest, isTrue);
    expect(loggedOut, isFalse);
    await tester.tap(find.text('Log out'));
    await tapDialogAction(tester, 'Log out');
    expect(find.text('Logged out'), findsOneWidget);
    await tapDialogAction(tester, 'Done');

    expect(auth.currentUser, isNull);
    expect(loggedOut, isTrue);
  });

  testWidgets('"Personal details" opens for a signed-in student', (tester) async {
    final auth = AuthStore(FixtureAuthRepository(sessionUser: const User(name: 'Michael Cruz')));
    await auth.restore();
    var opened = 0;
    await pumpProfile(tester, authStore: auth, onGoToPersonalDetails: () => opened++);

    await tester.ensureVisible(find.text('Personal details'));
    await tester.tap(find.text('Personal details'));
    expect(opened, 1);
    expect(find.text('Language'), findsNothing);
  });

  testWidgets('Guests are offered the login screen instead of account pages', (tester) async {
    var opened = 0;
    var loggedOut = false;
    await pumpProfile(tester, onGoToPersonalDetails: () => opened++, onLoggedOut: () => loggedOut = true);

    await tester.ensureVisible(find.text('Personal details'));
    await tester.tap(find.text('Personal details'));
    await tapDialogAction(tester, 'Log in');
    expect(opened, 0);
    expect(loggedOut, isTrue);
  });

  testWidgets('students do not see the Officer console entry', (tester) async {
    await pumpProfile(tester);
    expect(find.text('Officer console'), findsNothing);
  });

  testWidgets('officers get an Officer console entry (B5)', (tester) async {
    var opened = 0;
    final officer = AuthStore(
      FixtureAuthRepository(sessionUser: const User(name: 'Olive Officer', sr: '20-00001', role: UserRole.officer)),
    );
    await officer.restore();
    await pumpProfile(tester, authStore: officer, onOpenOfficerConsole: () => opened++);

    await tester.ensureVisible(find.text('Officer console'));
    await tester.tap(find.text('Officer console'));
    expect(opened, 1);
  });
}
