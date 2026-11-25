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
  });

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
