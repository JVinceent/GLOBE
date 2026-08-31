/// Services (Home carousel + All Services directory — Phase 4 / Phase 8). A
/// service opened from either entry point must resolve to the same route.
/// Ported from acicstance-app's `app/data/types.ts`.
library;

enum ServiceRoute { printing, schoolSupplies, hygiene, reviewerHub, academicContest, drrm }

class Service {
  const Service({
    required this.id,
    required this.name,
    required this.desc,
    this.route,
    required this.gradDark,
    required this.gradLight,
    required this.iconGrad,
    this.hasPhoto = false,
    this.imageAsset,
  });

  /// Stable slug, independent of array position.
  final String id;
  final String name;
  final String desc;

  /// Destination screen key. The source's `openServiceByIndex()` maps
  /// carousel position 0,1,2,3,5,6 to a real screen and leaves position 4
  /// (Student-to-Student Tutoring) unmapped — tapping it just shows "this
  /// screen isn't built yet." `route` is therefore null for that one entry;
  /// DO NOT invent a destination for it. The same `route` value must be used
  /// from both the Home carousel and the All Services directory (Phase 8's
  /// shared-destination requirement).
  final ServiceRoute? route;

  /// Hex pair for the dark-mode card gradient wash (--service-dark-1/2).
  final (int, int) gradDark;

  /// Hex pair for the light-mode card gradient wash (--service-light-1/2).
  final (int, int) gradLight;

  /// Hex pair for the icon tile gradient (--service-icon-grad equivalent).
  final (int, int) iconGrad;

  /// True for the one photo-backed hero card (Free Printing).
  final bool hasPhoto;

  /// The source embeds this photo as an inline base64 data URI with no
  /// standalone file in the repo, so it could not be extracted during
  /// migration (documented limitation — see fixtures/services.dart). The
  /// service card degrades gracefully to gradient-only when this is absent;
  /// supply a real asset path in a later phase.
  final String? imageAsset;
}
