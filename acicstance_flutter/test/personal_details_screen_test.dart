import 'package:acicstance_flutter/data/fixture/fixture_auth_repository.dart';
import 'package:acicstance_flutter/models/user.dart';
import 'package:acicstance_flutter/screens/personal_details_screen.dart';
import 'package:acicstance_flutter/state/auth_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('Saving updates the signed-in student after confirmation', (tester) async {
    final auth = AuthStore(
      FixtureAuthRepository(
        sessionUser: const User(name: 'Old Name', sr: '22-00001', section: 'IT 3101', program: 'BS Computer Science'),
      ),
    );
    await auth.restore();
    var wentBack = false;
    await tester.pumpWidget(testApp(PersonalDetailsScreen(onBack: () => wentBack = true), authStore: auth));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'New Name');
    await tester.tap(find.text('Save changes'));
    await tapDialogAction(tester, 'Save');
    expect(find.text('Details saved'), findsOneWidget);
    await tapDialogAction(tester, 'Done');

    expect(auth.currentUser?.name, 'New Name');
    expect(auth.currentUser?.sr, '22-00001');
    expect(wentBack, isTrue);
  });
}
