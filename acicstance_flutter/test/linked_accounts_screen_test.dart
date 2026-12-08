import 'package:acicstance_flutter/data/fixture/fixture_auth_repository.dart';
import 'package:acicstance_flutter/models/user.dart';
import 'package:acicstance_flutter/screens/linked_accounts_screen.dart';
import 'package:acicstance_flutter/state/auth_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('Shows which sign-in methods are connected', (tester) async {
    final auth = AuthStore(
      FixtureAuthRepository(
        sessionUser: const User(name: 'Student', email: '22-00001@g.batstate-u.edu.ph', providers: ['email']),
      ),
    );
    await auth.restore();
    await tester.pumpWidget(testApp(LinkedAccountsScreen(onBack: () {}), authStore: auth));
    await tester.pumpAndSettle();

    expect(find.text('Signed in as 22-00001@g.batstate-u.edu.ph'), findsOneWidget);
    expect(find.text('Connected'), findsOneWidget);
    expect(find.text('Not connected'), findsOneWidget);
  });
}
