import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../models/user.dart';
import '../repositories/auth_repository.dart';

/// [AuthRepository] backed by Supabase Auth + the `profiles` table
/// (BACKEND.md §3.6, migration 20261108000001).
///
/// SR Code → `<sr_code lowercased>@<studentEmailDomain>`. The server enforces
/// the domain (sign-up trigger); the client only maps.
///
/// Email confirmation matters here: it's what stops someone signing up with
/// another student's SR Code — the link goes to that student's school inbox.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client, {this.studentEmailDomain = 'g.batstate-u.edu.ph'}) {
    _authSub = _client.auth.onAuthStateChange.listen(_onAuthState);
  }

  final sb.SupabaseClient _client;

  /// Must match `app_config.allowed_email_domain` on the server.
  final String studentEmailDomain;

  final _changes = StreamController<User?>.broadcast();
  StreamSubscription<sb.AuthState>? _authSub;
  User? _current;

  @override
  User? get currentUser => _current;

  @override
  Stream<User?> get userChanges => _changes.stream;

  String emailForSrCode(String srCode) => '${srCode.trim().toLowerCase()}@$studentEmailDomain';

  @override
  Future<User?> restoreSession() async {
    final authUser = _client.auth.currentUser;
    if (authUser == null) return null;
    try {
      return _setCurrent(await _loadProfile(authUser.id));
    } on Object {
      // Profile unreadable (deleted account, expired session) → signed out.
      await _client.auth.signOut();
      return _setCurrent(null);
    }
  }

  @override
  Future<AuthResult> signInWithSrCode(String srCode, String password) async {
    if (!srCodePattern.hasMatch(srCode.trim())) {
      return const AuthResult.failure(AuthFailure.invalidCredentials);
    }
    try {
      final res = await _client.auth.signInWithPassword(email: emailForSrCode(srCode), password: password);
      final user = await _loadProfile(res.user!.id);
      return AuthResult.success(_setCurrent(user)!);
    } on Object catch (e) {
      return AuthResult.failure(_mapError(e));
    }
  }

  @override
  Future<AuthResult> signUp(SignupInput input) async {
    final sr = input.sr.trim();
    if (!srCodePattern.hasMatch(sr)) return const AuthResult.failure(AuthFailure.invalidSrCode);
    try {
      final res = await _client.auth.signUp(
        email: emailForSrCode(sr),
        password: input.password,
        data: {
          'full_name': input.name.trim(),
          'sr_code': sr,
          'section': input.section.trim(),
          'program': input.program,
          if (input.referral != null && input.referral!.trim().isNotEmpty) 'referral_code': input.referral!.trim(),
          if (input.privacyConsentVersion != null) 'privacy_consent_version': input.privacyConsentVersion,
        },
      );
      final authUser = res.user;
      // With confirmations on, an existing email returns a user with no
      // identities instead of an error (anti-enumeration).
      if (authUser == null || (authUser.identities?.isEmpty ?? false)) {
        return const AuthResult.failure(AuthFailure.duplicateAccount);
      }
      if (res.session == null) {
        return const AuthResult.failure(AuthFailure.emailNotConfirmed);
      }
      return AuthResult.success(_setCurrent(await _loadProfile(authUser.id))!);
    } on Object catch (e) {
      return AuthResult.failure(_mapError(e));
    }
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
    _setCurrent(null);
  }

  void dispose() {
    _authSub?.cancel();
    _changes.close();
  }

  // ---------------------------------------------------------------------------

  Future<User> _loadProfile(String id) async {
    final row = await _client.from('profiles').select().eq('id', id).single();
    return User(
      id: row['id'] as String,
      name: row['full_name'] as String,
      sr: row['sr_code'] as String?,
      section: row['section'] as String?,
      program: row['program'] as String?,
      referralCode: row['referral_code'] as String?,
      role: UserRole.parse(row['role'] as String?),
    );
  }

  void _onAuthState(sb.AuthState state) {
    // Session ended elsewhere (sign-out, refresh failure) → reflect it.
    if (state.event == sb.AuthChangeEvent.signedOut && _current != null) {
      _setCurrent(null);
    }
  }

  User? _setCurrent(User? user) {
    _current = user;
    _changes.add(user);
    return user;
  }

  static AuthFailure _mapError(Object e) {
    // Network failures surface as AuthRetryableFetchException (no dart:io —
    // this file must also compile for the officer web build).
    if (e is sb.AuthRetryableFetchException) return AuthFailure.network;
    if (e is sb.AuthException) {
      final code = e.code ?? '';
      final msg = e.message.toLowerCase();
      if (code == 'invalid_credentials' || msg.contains('invalid login credentials')) {
        return AuthFailure.invalidCredentials;
      }
      if (code == 'email_not_confirmed') return AuthFailure.emailNotConfirmed;
      if (code == 'user_already_exists' || msg.contains('already registered')) return AuthFailure.duplicateAccount;
      if (code == 'weak_password') return AuthFailure.weakPassword;
      // The sign-up trigger's error reaches the client as-is
      // (verified against the local stack: code P0001).
      if (msg.contains('email_domain_not_allowed')) return AuthFailure.emailDomainNotAllowed;
      if (msg.contains('privacy_consent_required')) return AuthFailure.consentRequired;
    }
    return AuthFailure.unknown;
  }
}
