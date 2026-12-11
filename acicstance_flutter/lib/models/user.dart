/// User / Auth models.
library;

/// Matches the `user_role` enum in Postgres (BACKEND.md §3.1).
enum UserRole {
  student,
  officer,
  admin;

  static UserRole parse(String? raw) =>
      UserRole.values.firstWhere((r) => r.name == raw, orElse: () => UserRole.student);
}

class User {
  const User({
    required this.name,
    this.id,
    this.sr,
    this.section,
    this.program,
    this.referral,
    this.referralCode,
    this.role = UserRole.student,
    this.guest = false,
    this.consented = true,
    this.email,
    this.providers = const [],
    this.avatarUrl,
  });

  /// Sign-in email (the school address).
  final String? email;

  /// Linked sign-in methods as Supabase names them: `email` (SR Code and
  /// password) and/or `google`.
  final List<String> providers;

  /// Google profile picture (`avatar_url`/`picture` from the sign-in). Null
  /// for SR Code logins, guests and fixtures.
  final String? avatarUrl;

  User copyWith({String? name, String? section, String? program}) => User(
    id: id,
    name: name ?? this.name,
    sr: sr,
    section: section ?? this.section,
    program: program ?? this.program,
    referral: referral,
    referralCode: referralCode,
    role: role,
    guest: guest,
    consented: consented,
    email: email,
    providers: providers,
    avatarUrl: avatarUrl,
  );

  /// Supabase auth user id (`profiles.id`). Null for guests and fixture users.
  final String? id;

  final String name;

  /// Student Register code, e.g. "21-00000". Absent for guest sessions.
  final String? sr;
  final String? section;
  final String? program;

  /// The referral code this user ENTERED at sign-up (fixture mode only).
  final String? referral;

  /// This user's OWN code to share with classmates (`profiles.referral_code`).
  final String? referralCode;

  final UserRole role;
  final bool guest;

  bool get isOfficer => role == UserRole.officer || role == UserRole.admin;

  bool get isAdmin => role == UserRole.admin;

  /// Agreed to the Privacy Notice (`profiles.privacy_consent_version` set).
  final bool consented;

  /// A first Google sign-in that hasn't finished the "Finish your profile"
  /// step yet (no consent, section or program) — BACKEND.md §3.6.
  bool get needsProfile => !guest && (!consented || section == null || program == null);
}
