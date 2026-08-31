import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/state/auth_store.dart';

/// Behavioral parity tests for [AuthStore] against acicstance-app's
/// `app/state/authStore.ts` — the 3 documented edge cases from
/// FLUTTER_MIGRATION.md Phase 2: no seeded account, duplicate-SR fails
/// signup, wrong SR/password both fail login silently (no distinction shown
/// to the user).
void main() {
  group('AuthStore', () {
    test('no seeded account — login fails for any SR before a signup this session', () {
      final store = AuthStore();
      final result = store.login('21-00000', 'anything');
      expect(result.ok, false);
      expect(store.currentUser, isNull);
    });

    test('signup succeeds and sets currentUser', () {
      final store = AuthStore();
      final result = store.signup(
        const SignupInput(name: 'Juan Dela Cruz', sr: '21-00000', section: 'BSCS 3A', program: 'BS Computer Science', password: 'password1'),
      );
      expect(result.ok, true);
      expect(result.duplicate, false);
      expect(store.currentUser?.name, 'Juan Dela Cruz');
    });

    test('duplicate SR Code fails signup with duplicate:true, does not overwrite', () {
      final store = AuthStore();
      store.signup(
        const SignupInput(name: 'Juan Dela Cruz', sr: '21-00000', section: 'BSCS 3A', program: 'BS Computer Science', password: 'password1'),
      );
      final second = store.signup(
        const SignupInput(name: 'Maria Santos', sr: '21-00000', section: 'BSCS 3B', program: 'BS Information Technology', password: 'password2'),
      );
      expect(second.ok, false);
      expect(second.duplicate, true);

      // Original profile still logs in with its own password — not overwritten.
      final login = store.login('21-00000', 'password1');
      expect(login.ok, true);
      expect(login.user?.name, 'Juan Dela Cruz');
    });

    test('login after signup in the same session succeeds', () {
      final store = AuthStore();
      store.signup(
        const SignupInput(name: 'Juan Dela Cruz', sr: '21-00000', section: 'BSCS 3A', program: 'BS Computer Science', password: 'password1'),
      );
      store.logout();
      expect(store.currentUser, isNull);

      final result = store.login('21-00000', 'password1');
      expect(result.ok, true);
      expect(result.user?.name, 'Juan Dela Cruz');
    });

    test('wrong password fails login the same way as an unknown SR (no distinction)', () {
      final store = AuthStore();
      store.signup(
        const SignupInput(name: 'Juan Dela Cruz', sr: '21-00000', section: 'BSCS 3A', program: 'BS Computer Science', password: 'password1'),
      );
      store.logout();

      final wrongPassword = store.login('21-00000', 'wrong');
      final unknownSr = store.login('99-99999', 'anything');

      expect(wrongPassword.ok, false);
      expect(unknownSr.ok, false);
      expect(wrongPassword.user, isNull);
      expect(unknownSr.user, isNull);
    });

    test('continueAsGuest sets a guest User with no SR', () {
      final store = AuthStore();
      final guest = store.continueAsGuest();
      expect(guest.guest, true);
      expect(guest.name, 'Guest');
      expect(guest.sr, isNull);
      expect(store.currentUser, guest);
    });

    test('logout clears currentUser', () {
      final store = AuthStore();
      store.continueAsGuest();
      expect(store.currentUser, isNotNull);
      store.logout();
      expect(store.currentUser, isNull);
    });
  });
}
