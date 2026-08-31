import 'package:flutter/foundation.dart';
import '../models/user.dart';

/// Local fixture authentication only — mirrors INDEX.HTML's
/// `studentProfiles` object and `currentUser` variable (~line 1682) exactly,
/// via acicstance-app's `app/state/authStore.ts`:
///   - `studentProfiles` starts EMPTY on every launch and only ever gains
///     entries via Sign Up in the current session. There is no seeded demo
///     account and no persistence (the source has no localStorage at all) —
///     so logging in only works after signing up in the same session, same
///     as the source. Do NOT add shared_preferences/persistence here; that
///     would be inventing behavior the source doesn't have (Migration.md
///     Phase 2: "front-end phase: local fixture authentication").
///   - A later backend phase replaces this store's internals with a real
///     auth service without changing the screen code that calls it.
class StoredProfile {
  const StoredProfile({
    required this.name,
    required this.sr,
    required this.section,
    required this.program,
    required this.password,
    this.referral,
  });

  final String name;
  final String sr;
  final String section;
  final String program;
  final String password;
  final String? referral;

  User toUser() => User(name: name, sr: sr, section: section, program: program, referral: referral);
}

class SignupInput {
  const SignupInput({
    required this.name,
    required this.sr,
    required this.section,
    required this.program,
    required this.password,
    this.referral,
  });

  final String name;
  final String sr;
  final String section;
  final String program;
  final String password;
  final String? referral;
}

class LoginResult {
  const LoginResult({required this.ok, this.user});
  final bool ok;
  final User? user;
}

class SignupResult {
  const SignupResult({required this.ok, this.duplicate = false, this.user});
  final bool ok;
  final bool duplicate;
  final User? user;
}

class AuthStore extends ChangeNotifier {
  final Map<String, StoredProfile> _studentProfiles = {};
  User? _currentUser;
  User? get currentUser => _currentUser;

  /// Mirrors the source's login handler: unknown SR or wrong password both
  /// just fail (no distinction shown to the user — see loginForm's submit
  /// handler in INDEX.HTML).
  LoginResult login(String sr, String password) {
    final profile = _studentProfiles[sr];
    if (profile == null || profile.password != password) return const LoginResult(ok: false);
    _currentUser = profile.toUser();
    notifyListeners();
    return LoginResult(ok: true, user: _currentUser);
  }

  /// Mirrors the source's signup handler: an existing SR Code fails with
  /// `duplicate: true` instead of overwriting the profile.
  SignupResult signup(SignupInput input) {
    if (_studentProfiles.containsKey(input.sr)) {
      return const SignupResult(ok: false, duplicate: true);
    }
    final profile = StoredProfile(
      name: input.name,
      sr: input.sr,
      section: input.section,
      program: input.program,
      password: input.password,
      referral: input.referral,
    );
    _studentProfiles[input.sr] = profile;
    _currentUser = profile.toUser();
    notifyListeners();
    return SignupResult(ok: true, user: _currentUser);
  }

  User continueAsGuest() {
    const guest = User(name: 'Guest', guest: true);
    _currentUser = guest;
    notifyListeners();
    return guest;
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
