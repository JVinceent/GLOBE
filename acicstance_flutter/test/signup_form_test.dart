import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/screens/auth/signup_form.dart';
import 'package:acicstance_flutter/screens/privacy_notice_screen.dart';
import 'helpers/test_app.dart';

/// Sign Up form: Privacy Notice consent is required (RA 10173, BACKEND.md
/// §8.1) and the notice is reachable from the checkbox. Runs on the fixture
/// auth repository; the server-side rule is covered by pgTAP.
void main() {
  Future<({List<String> successes})> pumpForm(WidgetTester tester) async {
    final successes = <String>[];
    await pumpTestApp(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: SignUpForm(onSuccess: successes.add, onDuplicate: () {}),
        ),
      ),
    );
    return (successes: successes);
  }

  Future<void> fillValidForm(WidgetTester tester) async {
    await tester.enterText(find.widgetWithText(TextField, 'Juan A. Dela Cruz'), 'Maria Santos');
    await tester.enterText(find.widgetWithText(TextField, '21-00000'), '21-00001');
    await tester.enterText(find.widgetWithText(TextField, 'BSCS 1101'), 'CS-3101');
    await tester.enterText(find.widgetWithText(TextField, 'At least 8 characters'), 'password123');
    await tester.ensureVisible(find.text('Select program'));
    await tester.tap(find.text('Select program'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('BS Computer Science').last);
    await tester.pumpAndSettle();
  }

  Future<void> tapCreate(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await pumpDialog(tester);
  }

  testWidgets('without consent: shows the consent message and does not sign up', (tester) async {
    final form = await pumpForm(tester);
    await fillValidForm(tester);

    await tapCreate(tester);

    expect(find.text('Please agree to the Privacy Notice to create an account.'), findsOneWidget);
    expect(form.successes, isEmpty);
  });

  testWidgets('the Privacy Notice link opens the full notice', (tester) async {
    await pumpForm(tester);

    await tester.ensureVisible(find.text('Privacy Notice'));
    await tester.tap(find.text('Privacy Notice'));
    await tester.pumpAndSettle();

    expect(find.byType(PrivacyNoticeScreen), findsOneWidget);
    expect(find.text('Who we are'), findsOneWidget);
  });

  testWidgets('with consent: account is created', (tester) async {
    final form = await pumpForm(tester);
    await fillValidForm(tester);

    await tester.ensureVisible(find.bySemanticsLabel('I agree to the Privacy Notice'));
    await tester.tap(find.bySemanticsLabel('I agree to the Privacy Notice'));
    await tester.pump();
    await tapCreate(tester);

    expect(form.successes, isEmpty);
    await tapDialogAction(tester, 'Create account');
    expect(find.text('Account created'), findsOneWidget);
    await tapDialogAction(tester, 'Continue');
    expect(form.successes, ['Maria']);
  });
}
