import 'package:acicstance_flutter/data/backend.dart';
import 'package:acicstance_flutter/data/fixture/fixture_auth_repository.dart';
import 'package:acicstance_flutter/data/repositories/referrals_repository.dart';
import 'package:acicstance_flutter/main.dart';
import 'package:acicstance_flutter/models/print_request.dart';
import 'package:acicstance_flutter/models/user.dart';
import 'package:acicstance_flutter/screens/referrals_screen.dart';
import 'package:acicstance_flutter/screens/splash_screen.dart';
import 'package:acicstance_flutter/state/auth_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'helpers/test_app.dart';

class _Referrals implements ReferralsRepository {
  _Referrals(this.data, {this.error});

  final RequestException? error;

  final ReferralOverview data;
  int reads = 0;

  @override
  Future<ReferralOverview> overview() async {
    reads++;
    if (error != null) throw error!;
    return data;
  }
}

void main() {
  const user = User(name: 'Test Student', id: 'fixture-account', referralCode: 'A12B34C5');
  const empty = ReferralOverview(joined: 0, pointsEarned: 0, entries: []);

  Future<void> pumpReferrals(WidgetTester tester, _Referrals data, {User? account, VoidCallback? onSignIn}) async {
    await tester.binding.setSurfaceSize(const Size(403, 881));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final auth = AuthStore(FixtureAuthRepository(sessionUser: account));
    await auth.restore();
    await tester.pumpWidget(
      testApp(
        Provider<ReferralsRepository>.value(
          value: data,
          child: ReferralsScreen(
            webBase: Uri.parse('https://example.test/app/'),
            onBack: () {},
            onSignIn: onSignIn ?? () {},
            onTapNotifications: () {},
          ),
        ),
        authStore: auth,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Guests can sign in and never request private referral activity', (tester) async {
    final data = _Referrals(empty);
    var signedIn = false;
    await pumpReferrals(
      tester,
      data,
      account: const User(name: 'Guest', guest: true),
      onSignIn: () => signedIn = true,
    );
    expect(data.reads, 0);
    expect(find.text('Share link'), findsNothing);
    await tester.tap(find.text('Sign in'));
    expect(signedIn, isTrue);
  });

  testWidgets('A failed load is not presented as an empty history', (tester) async {
    await pumpReferrals(tester, _Referrals(empty, error: const RequestException(RequestFailure.unknown)), account: user);
    expect(tester.takeException(), isA<RequestException>());
    expect(find.text('Referral history is unavailable'), findsOneWidget);
    expect(find.text('No referrals yet'), findsNothing);
    expect(find.text('A12B34C5'), findsOneWidget);
  });

  testWidgets('Share and Copy use the signed-in student’s actual code in the invitation link', (tester) async {
    const share = MethodChannel('dev.fluttercommunity.plus/share');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    MethodCall? shareCall;
    MethodCall? copyCall;
    messenger.setMockMethodCallHandler(share, (call) async {
      shareCall = call;
      return '';
    });
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copyCall = call;
      return null;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(share, null);
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    });

    final data = _Referrals(empty);
    await pumpReferrals(tester, data, account: user);
    const expected = 'https://example.test/app/#/r/A12B34C5';
    expect(find.text('example.test/app/#/r/A12B34C5'), findsOneWidget);
    expect(find.text('A12B34C5'), findsOneWidget);
    expect(data.reads, 1);
    expect(find.text('No referrals yet'), findsOneWidget);

    await tester.tap(find.text('Share link'));
    await tester.pumpAndSettle();
    expect(shareCall?.method, 'share');
    expect(shareCall?.arguments['text'], expected);

    await tester.tap(find.text('Copy link'));
    await pumpDialog(tester);
    expect(copyCall?.arguments['text'], expected);
    expect(find.text('Referral link copied'), findsOneWidget);
  });

  testWidgets('Recent activity shows real rows from the repository and expands beyond three', (tester) async {
    final data = _Referrals(
      ReferralOverview(
        joined: 2,
        pointsEarned: 50,
        entries: [
          for (var i = 0; i < 4; i++)
            ReferralEntry(
              maskedEmail: '$i*****@example.test',
              createdAt: DateTime.utc(2026, 1, 10 - i),
              completed: i == 0,
            ),
        ],
      ),
    );
    await pumpReferrals(tester, data, account: user);

    expect(find.text('0*****@example.test'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Pending'), findsNWidgets(2));
    expect(find.text('3*****@example.test'), findsNothing);

    expect(find.text('4'), findsOneWidget); // Invited
    expect(find.text('50 pts'), findsNWidgets(2)); // banner and Points earned

    await tester.ensureVisible(find.text('0*****@example.test'));
    await tester.tap(find.text('0*****@example.test'));
    await pumpDialog(tester);
    expect(find.text('Referral completed'), findsOneWidget);
    await tapDialogAction(tester, 'Dismiss');

    await tester.ensureVisible(find.text('View All'));
    await tester.tap(find.text('View All'));
    await tester.pumpAndSettle();
    expect(find.text('3*****@example.test'), findsOneWidget);
  });

  testWidgets('An incoming referral link opens Sign Up with the entered referral code', (tester) async {
    final repositories = Repositories.fixture();
    await tester.pumpWidget(AcicstanceApp(repositories: repositories));
    await tester.pump();
    final router = GoRouter.of(tester.element(find.byType(SplashScreen)));
    router.go('/r/A12B34C5');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('A12B34C5'), findsOneWidget);
    expect(find.text('Referral code (optional)'), findsOneWidget);
  });
}
