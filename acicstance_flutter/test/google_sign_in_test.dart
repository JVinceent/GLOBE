import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/data/fixture/fixture_auth_repository.dart';
import 'package:acicstance_flutter/models/user.dart';
import 'package:acicstance_flutter/screens/auth_screen.dart';
import 'package:acicstance_flutter/state/auth_store.dart';

import 'helpers/test_app.dart';

/// "Continue with Google" (BACKEND.md §3.6): hidden without a client ID; a
/// first sign-in must finish its profile (section, program, consent) before
/// entering the app.
void main() {
  testWidgets('no Google client ID → no Google button', (tester) async {
    await tester.pumpWidget(testApp(AuthScreen(onDone: () {})));
    await settle(tester);
    expect(find.text('Continue with Google'), findsNothing);
  });

  testWidgets('forgotten password points to Google when it is available', (tester) async {
    final auth = AuthStore(FixtureAuthRepository(googleUser: const User(name: 'Gina Google', sr: '24-01111')));
    await tester.pumpWidget(testApp(AuthScreen(onDone: () {}), authStore: auth));
    await settle(tester);

    await tester.tap(find.text('Forgot password?'));
    await settle(tester);

    expect(
      find.text('Use Continue with Google with your school account. It signs in to the same account.'),
      findsOneWidget,
    );
  });

  testWidgets('first Google sign-in finishes the profile, then enters the app', (tester) async {
    var entered = 0;
    final auth = AuthStore(
      FixtureAuthRepository(googleUser: const User(name: 'Gina Google', sr: '24-01111', consented: false)),
    );
    await tester.pumpWidget(testApp(AuthScreen(onDone: () => entered++), authStore: auth));
    await settle(tester);

    await tester.tap(find.text('Continue with Google'));
    await tapDialogAction(tester, 'Continue');
    await settle(tester);
    expect(find.text('Finish your profile'), findsOneWidget);

    await tester.tap(find.text('Finish'));
    await tester.pump();
    expect(find.text('Enter your section.'), findsOneWidget, reason: 'section and program are required');

    await tester.enterText(find.byType(TextField).first, 'BSCS 3A');
    await tester.tap(find.text('Select program'));
    await settle(tester);
    await tester.tap(find.text('BS Computer Science').last);
    await settle(tester);
    await tester.tap(find.text('Finish'));
    await tapDialogAction(tester, 'Save profile');
    await settle(tester);
    expect(find.text('Welcome, Gina'), findsOneWidget);
    await tapDialogAction(tester, 'Continue');

    expect(auth.currentUser?.needsProfile, isFalse);
    expect(entered, 1);
  });
}

/// The Auth screen's ambient background never stops animating, so step time
/// forward instead of pumpAndSettle.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}
