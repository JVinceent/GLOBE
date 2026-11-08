import 'dart:async';

import '../../models/user.dart';
import '../repositories/auth_repository.dart';

/// [AuthRepository] with the prototype's exact behaviour (INDEX.HTML's
/// `studentProfiles`): profiles live in memory, start EMPTY every launch, and
/// login only works after signing up in the same session. No persistence.
/// Default for tests, goldens and offline demos.
///
/// [sessionUser] lets a test start "already signed in" (e.g. as an officer):
/// [restoreSession] returns it.
class FixtureAuthRepository implements AuthRepository {
  FixtureAuthRepository({User? sessionUser}) : _session = sessionUser;

  final User? _session;

  final Map<String, ({User user, String password})> _profiles = {};
  final _changes = StreamController<User?>.broadcast();
  User? _current;

  @override
  User? get currentUser => _current;

  @override
  Stream<User?> get userChanges => _changes.stream;

  @override
  Future<User?> restoreSession() async => _current = _session; // nothing persists otherwise

  @override
  Future<AuthResult> signInWithSrCode(String srCode, String password) async {
    final entry = _profiles[srCode];
    if (entry == null || entry.password != password) {
      return const AuthResult.failure(AuthFailure.invalidCredentials);
    }
    return _setCurrent(entry.user);
  }

  @override
  Future<AuthResult> signUp(SignupInput input) async {
    if (_profiles.containsKey(input.sr)) {
      return const AuthResult.failure(AuthFailure.duplicateAccount);
    }
    final user = User(
      name: input.name,
      sr: input.sr,
      section: input.section,
      program: input.program,
      referral: input.referral,
    );
    _profiles[input.sr] = (user: user, password: input.password);
    return _setCurrent(user);
  }

  @override
  Future<void> signOut() async {
    _current = null;
    _changes.add(null);
  }

  AuthResult _setCurrent(User user) {
    _current = user;
    _changes.add(user);
    return AuthResult.success(user);
  }
}
