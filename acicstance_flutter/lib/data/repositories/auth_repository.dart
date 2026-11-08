import '../../models/user.dart';

/// Sign-up form input (SR Code path).
class SignupInput {
  const SignupInput({
    required this.name,
    required this.sr,
    required this.section,
    required this.program,
    required this.password,
    this.referral,
    this.privacyConsentVersion,
  });

  final String name;
  final String sr;
  final String section;
  final String program;
  final String password;
  final String? referral;

  /// Privacy Notice version the student agreed to (required by the server
  /// for SR Code sign-ups).
  final String? privacyConsentVersion;
}

/// Why an auth call failed — each maps to one toast in the UI.
enum AuthFailure {
  /// Wrong SR Code or password (deliberately not distinguished).
  invalidCredentials,

  /// SR Code (i.e. its school email) already has an account.
  duplicateAccount,

  /// SR Code has characters the email mapping can't use.
  invalidSrCode,

  /// Server refused the email domain (BACKEND.md §3.6 domain lock).
  emailDomainNotAllowed,

  /// Password rejected by the server's rules.
  weakPassword,

  /// Account exists but the school-email confirmation link hasn't been
  /// opened yet (also returned right after sign-up when confirmation is on).
  emailNotConfirmed,

  /// Sign-up without agreeing to the Privacy Notice.
  consentRequired,

  /// Couldn't reach the server.
  network,

  unknown,
}

class AuthResult {
  const AuthResult.success(User this.user) : failure = null;
  const AuthResult.failure(AuthFailure this.failure) : user = null;

  final User? user;
  final AuthFailure? failure;

  bool get ok => user != null;
}

/// Student authentication (BACKEND.md §3.6). Guests never touch this — guest
/// mode is local to [AuthStore].
///
/// SR Code + password maps to `<sr_code>@<school domain>` behind the scenes;
/// Google sign-in is added to this interface in the Google part of B1.
abstract interface class AuthRepository {
  /// The signed-in user, if a session is active (after [restoreSession]).
  User? get currentUser;

  /// Emits whenever the signed-in user changes (sign-in, sign-out, expiry).
  Stream<User?> get userChanges;

  /// Loads the profile for a session persisted from a previous launch.
  /// Returns the user, or null if there is no (valid) session.
  Future<User?> restoreSession();

  Future<AuthResult> signInWithSrCode(String srCode, String password);

  Future<AuthResult> signUp(SignupInput input);

  Future<void> signOut();
}

/// SR Codes allowed by the email mapping (same rule as `profiles.sr_code`).
final srCodePattern = RegExp(r'^[A-Za-z0-9-]{3,32}$');
