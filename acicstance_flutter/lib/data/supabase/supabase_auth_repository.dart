import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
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
  SupabaseAuthRepository(this._client, {this.studentEmailDomain = 'g.batstate-u.edu.ph', this.googleWebClientId}) {
    _authSub = _client.auth.onAuthStateChange.listen(_onAuthState);
  }

  final sb.SupabaseClient _client;

  /// Must match `app_config.allowed_email_domain` on the server.
  final String studentEmailDomain;

  /// The Google Cloud **Web** client ID (`GOOGLE_WEB_CLIENT_ID` dart-define).
  /// The Android app asks Google for an ID token addressed to it, which
  /// Supabase's Google provider accepts. Not a secret. Empty hides
  /// "Continue with Google".
  final String? googleWebClientId;
  Future<void>? _googleReady;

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
  bool get supportsGoogle => (googleWebClientId ?? '').isNotEmpty;

  @override
  Future<AuthResult> signInWithGoogle() async {
    if (!supportsGoogle) return const AuthResult.failure(AuthFailure.canceled);
    try {
      if (kIsWeb) {
        // google_sign_in can't open its picker from our own button on web, so
        // the desk-PC build uses Supabase's redirect flow; restoreSession
        // picks the session up when the browser comes back.
        await _client.auth.signInWithOAuth(
          sb.OAuthProvider.google,
          redirectTo: Uri.base.origin,
          queryParams: {'hd': studentEmailDomain, 'prompt': 'select_account'},
        );
        return const AuthResult.failure(AuthFailure.canceled);
      }
      final google = GoogleSignIn.instance;
      // hostedDomain only steers the picker; the sign-up trigger is the real
      // domain check.
      await (_googleReady ??= google.initialize(serverClientId: googleWebClientId, hostedDomain: studentEmailDomain));
      final account = await google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) return const AuthResult.failure(AuthFailure.unknown);
      final res = await _client.auth.signInWithIdToken(provider: sb.OAuthProvider.google, idToken: idToken);
      return AuthResult.success(_setCurrent(await _loadProfile(res.user!.id))!);
    } on GoogleSignInException catch (e) {
      final closed = e.code == GoogleSignInExceptionCode.canceled || e.code == GoogleSignInExceptionCode.interrupted;
      return AuthResult.failure(closed ? AuthFailure.canceled : AuthFailure.unknown);
    } on Object catch (e) {
      // Let the student pick a different account next time.
      await _signOutGoogle();
      var failure = _mapError(e);
      // A personal Gmail is refused by the sign-up trigger; on the ID-token
      // path GoTrue only reports "Database error saving new user".
      if (failure == AuthFailure.unknown && e is sb.AuthException && e.message.toLowerCase().contains('database error')) {
        failure = AuthFailure.emailDomainNotAllowed;
      }
      return AuthResult.failure(failure);
    }
  }

  @override
  Future<User> completeProfile({required String section, required String program, required String consentVersion}) async {
    await _client.rpc(
      'complete_profile',
      params: {'p_section': section, 'p_program': program, 'p_consent_version': consentVersion},
    );
    return _setCurrent(await _loadProfile(_client.auth.currentUser!.id))!;
  }

  @override
  Future<User> updateProfile({required String name, required String section, required String program}) async {
    final id = _client.auth.currentUser!.id;
    // RLS limits this to the caller's own row and these three columns.
    // `single()` makes a silently filtered update throw instead of passing.
    await _client
        .from('profiles')
        .update({'full_name': name, 'section': section, 'program': program})
        .eq('id', id)
        .select()
        .single();
    return _setCurrent(await _loadProfile(id))!;
  }

  @override
  Future<void> signOut() async {
    await _signOutGoogle();
    await _client.auth.signOut();
    _setCurrent(null);
  }

  Future<void> _signOutGoogle() async {
    if (kIsWeb || _googleReady == null) return;
    try {
      await GoogleSignIn.instance.signOut();
    } on Object {
      // Best effort — the Supabase session is what matters.
    }
  }

  void dispose() {
    _authSub?.cancel();
    _changes.close();
  }

  // ---------------------------------------------------------------------------

  String? _avatarUrl() {
    final meta = _client.auth.currentUser?.userMetadata;
    final url = (meta?['avatar_url'] ?? meta?['picture']) as String?;
    return (url == null || url.isEmpty) ? null : url;
  }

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
      consented: row['privacy_consent_version'] != null,
      email: _client.auth.currentUser?.email,
      avatarUrl: _avatarUrl(),
      providers: [for (final identity in _client.auth.currentUser?.identities ?? const []) identity.provider],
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
