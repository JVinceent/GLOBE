/// User / Auth models. Ported from acicstance-app's `app/data/types.ts`
/// (Phase 2 — local fixture authentication only, mirrors `studentProfiles` in
/// INDEX.HTML: an in-memory dictionary keyed by SR Code, no persistence).
library;

class User {
  const User({required this.name, this.sr, this.section, this.program, this.referral, this.guest = false});

  final String name;

  /// Student Register code, e.g. "21-00000". Absent for guest sessions.
  final String? sr;
  final String? section;
  final String? program;
  final String? referral;
  final bool guest;
}
