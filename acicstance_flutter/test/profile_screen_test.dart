import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:acicstance_flutter/screens/profile_screen.dart';
import 'package:acicstance_flutter/state/auth_store.dart';
import 'package:acicstance_flutter/state/theme_store.dart';
import 'package:acicstance_flutter/state/toast_store.dart';
import 'package:acicstance_flutter/theme/app_theme.dart';
import 'package:acicstance_flutter/widgets/app_toast.dart';
import 'package:acicstance_flutter/widgets/app_toggle.dart';
import 'package:acicstance_flutter/data/fixture/fixture_auth_repository.dart';
import 'package:acicstance_flutter/models/user.dart';

/// Behavioral parity for Profile against acicstance-app's
/// `app/screens/Profile.tsx`: the guest/student identity fallback
/// (`updateProfileView()`'s exact quirk — a null currentUser falls through
/// to the same "Hello, Guest" display as an actual guest session), the dark
/// mode toggle actually flipping the real [ThemeStore], log out clearing
/// [AuthStore.currentUser] and calling back out to the caller, and every
/// documented stub (Personal details, Linked accounts, Language) showing
/// the source's placeholder toast rather than doing anything real.
void main() {
  Future<void> pumpProfile(
    WidgetTester tester, {
    AuthStore? authStore,
    ThemeStore? themeStore,
    VoidCallback? onLoggedOut,
    VoidCallback? onOpenPrintQueue,
    VoidCallback? onOpenItemRequests,
    bool withToast = false,
  }) async {
    final auth = authStore ?? AuthStore(FixtureAuthRepository());
    final themeStoreInstance = themeStore ?? ThemeStore();
    final theme = AppTheme.forMode(ThemeMode2.light);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider.value(value: themeStoreInstance),
          ChangeNotifierProvider(create: (_) => ToastStore()),
        ],
        // AppThemeScope wraps the WHOLE MaterialApp (matching main.dart),
        // not just `home:` — otherwise AppToast, injected by `builder`
        // above `home:` in the tree, has no AppThemeScope ancestor (see
        // inbox_screen_test.dart, which found this the hard way in Phase 5).
        child: AppThemeScope(
          theme: theme,
          child: MaterialApp(
            theme: theme.toThemeData(),
            builder: withToast ? (context, child) => Stack(children: [?child, const AppToast()]) : null,
            home: ProfileScreen(
              onGoToRewards: () {},
              onGoToInbox: () {},
              onGoToFeedback: () {},
              onLoggedOut: onLoggedOut ?? () {},
              onOpenPrintQueue: onOpenPrintQueue ?? () {},
              onOpenItemRequests: onOpenItemRequests,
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

  testWidgets('Signed-in student shows their first name, SR, and program', (tester) async {
    final auth = AuthStore(FixtureAuthRepository());
    await auth.signup(const SignupInput(name: 'Michael Cruz', sr: 'SR-24-01059', section: 'BSIT-3A', program: 'BSIT', password: 'x'));

    await pumpProfile(tester, authStore: auth);

    expect(find.text('Hello, Michael'), findsOneWidget);
    expect(find.text('SR-24-01059 · BSIT'), findsOneWidget);
    expect(find.text('M'), findsOneWidget);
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
    await tester.pump();

    expect(auth.currentUser, isNull);
    expect(loggedOut, isTrue);
  });

  testWidgets('"Personal details" shows the documented stub toast', (tester) async {
    await pumpProfile(tester, withToast: true);

    // See the "Dark mode" test above for why ensureVisible is needed —
    // "Personal details" also sits below the default test viewport's fold.
    await tester.ensureVisible(find.text('Personal details'));
    await tester.tap(find.text('Personal details'));
    await tester.pump();
    // Advance partway into AppToast's ~320ms enter tween — see
    // inbox_screen_test.dart's doc comment for why not pumpAndSettle.
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Personal details — this screen isn’t built yet.'), findsOneWidget);
  });

  testWidgets('students do not see the officer Print queue entry', (tester) async {
    await pumpProfile(tester);
    expect(find.text('Print queue'), findsNothing);
  });

  testWidgets('officers get a Print queue entry that opens the print desk', (tester) async {
    var opened = 0;
    final officer = AuthStore(
      FixtureAuthRepository(sessionUser: const User(name: 'Olive Officer', sr: '20-00001', role: UserRole.officer)),
    );
    await officer.restore();
    await pumpProfile(tester, authStore: officer, onOpenPrintQueue: () => opened++);

    await tester.ensureVisible(find.text('Print queue'));
    await tester.tap(find.text('Print queue'));
    expect(opened, 1);
  });

  testWidgets('officers get an Item requests entry that opens the item desk (B4)', (tester) async {
    var opened = 0;
    final officer = AuthStore(
      FixtureAuthRepository(sessionUser: const User(name: 'Olive Officer', sr: '20-00001', role: UserRole.officer)),
    );
    await officer.restore();
    await pumpProfile(tester, authStore: officer, onOpenPrintQueue: () {}, onOpenItemRequests: () => opened++);

    await tester.ensureVisible(find.text('Item requests'));
    await tester.tap(find.text('Item requests'));
    expect(opened, 1);
  });
}
