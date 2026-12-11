import 'dart:async';

import 'package:flutter/foundation.dart';
import '../data/repositories/auth_repository.dart';
import '../models/user.dart';

export '../data/repositories/auth_repository.dart' show AuthFailure, AuthResult, SignupInput;

/// App-wide auth state for the UI. Students authenticate through
/// [AuthRepository] (fixture in tests/offline, Supabase from B1); guest mode
/// is purely local and never touches the backend.
///
/// Session persistence is now allowed (CLAUDE.md rule 5): with Supabase the
/// session survives restarts and [restore] picks it up at launch. The fixture
/// repository still starts empty every launch, like the prototype.
class AuthStore extends ChangeNotifier {
  AuthStore(this._repository) {
    _sub = _repository.userChanges.listen((user) {
      // Ignore repository changes while a guest is browsing.
      if (_currentUser?.guest ?? false) return;
      _currentUser = user;
      notifyListeners();
    });
  }

  final AuthRepository _repository;
  StreamSubscription<User?>? _sub;

  User? _currentUser;
  User? get currentUser => _currentUser;

  bool get isSignedIn => _currentUser != null && !_currentUser!.guest;

  /// Restores a persisted session (call once at startup). Returns the user,
  /// or null when there's nothing to restore.
  Future<User?> restore() async {
    final user = await _repository.restoreSession();
    _currentUser = user;
    notifyListeners();
    return user;
  }

  Future<AuthResult> login(String sr, String password) => _repository.signInWithSrCode(sr, password);

  Future<AuthResult> signup(SignupInput input) => _repository.signUp(input);

  bool get supportsGoogle => _repository.supportsGoogle;

  Future<AuthResult> continueWithGoogle() => _repository.signInWithGoogle();

  Future<User> completeProfile({required String section, required String program, required String consentVersion}) =>
      _repository.completeProfile(section: section, program: program, consentVersion: consentVersion);

  Future<User> updateProfile({required String name, required String section, required String program}) =>
      _repository.updateProfile(name: name, section: section, program: program);

  User continueAsGuest() {
    const guest = User(name: 'Guest', guest: true);
    _currentUser = guest;
    notifyListeners();
    return guest;
  }

  Future<void> logout() async {
    final wasGuest = _currentUser?.guest ?? false;
    _currentUser = null;
    notifyListeners();
    if (!wasGuest) await _repository.signOut();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
