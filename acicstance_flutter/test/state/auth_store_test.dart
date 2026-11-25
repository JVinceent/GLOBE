import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/data/fixture/fixture_auth_repository.dart';
import 'package:acicstance_flutter/state/auth_store.dart';

/// [AuthStore] over the fixture repository — the prototype's documented edge
/// cases: no seeded account, duplicate SR fails sign-up, wrong SR and wrong
/// password fail login identically. The Supabase behaviour of the same rules
/// is covered by supabase/tests (pgTAP).
void main() {
  const juan = SignupInput(
    name: 'Juan Dela Cruz',
    sr: '21-00000',
    section: 'BSCS 3A',
    program: 'BS Computer Science',
    password: 'password1',
  );

  AuthStore newStore() => AuthStore(FixtureAuthRepository());

  group('AuthStore', () {
    test('no seeded account — login fails for any SR before a signup this session', () async {
      final store = newStore();
      final result = await store.login('21-00000', 'anything');
      expect(result.ok, false);
      expect(result.failure, AuthFailure.invalidCredentials);
      expect(store.currentUser, isNull);
    });

    test('signup succeeds and sets currentUser', () async {
      final store = newStore();
      final result = await store.signup(juan);
      await pumpEventQueue();
      expect(result.ok, true);
      expect(store.currentUser?.name, 'Juan Dela Cruz');
      expect(store.isSignedIn, true);
    });

    test('duplicate SR Code fails signup with duplicateAccount, does not overwrite', () async {
      final store = newStore();
      await store.signup(juan);
      final second = await store.signup(
        const SignupInput(name: 'Maria Santos', sr: '21-00000', section: 'BSCS 3B', program: 'BS Information Technology', password: 'password2'),
      );
      expect(second.ok, false);
      expect(second.failure, AuthFailure.duplicateAccount);

      // Original profile still logs in with its own password — not overwritten.
      final login = await store.login('21-00000', 'password1');
      expect(login.ok, true);
      expect(login.user?.name, 'Juan Dela Cruz');
    });

    test('login after signup and logout in the same session succeeds', () async {
      final store = newStore();
      await store.signup(juan);
      await store.logout();
      expect(store.currentUser, isNull);

      final result = await store.login('21-00000', 'password1');
      await pumpEventQueue();
      expect(result.ok, true);
      expect(store.currentUser?.name, 'Juan Dela Cruz');
    });

    test('wrong password fails login the same way as an unknown SR (no distinction)', () async {
      final store = newStore();
      await store.signup(juan);
      await store.logout();

      final wrongPassword = await store.login('21-00000', 'wrong');
      final unknownSr = await store.login('99-99999', 'anything');

      expect(wrongPassword.failure, AuthFailure.invalidCredentials);
      expect(unknownSr.failure, AuthFailure.invalidCredentials);
    });

    test('restore finds nothing in fixture mode (no persistence)', () async {
      final store = newStore();
      expect(await store.restore(), isNull);
      expect(store.currentUser, isNull);
    });

    test('continueAsGuest sets a guest User with no SR', () {
      final store = newStore();
      final guest = store.continueAsGuest();
      expect(guest.guest, true);
      expect(guest.name, 'Guest');
      expect(guest.sr, isNull);
      expect(store.currentUser, guest);
      expect(store.isSignedIn, false);
    });

    test('logout clears currentUser', () async {
      final store = newStore();
      store.continueAsGuest();
      await store.logout();
      expect(store.currentUser, isNull);
    });
  });
}
