import '../../models/models.dart';

/// Ported verbatim from the `services` array in INDEX.HTML (source order
/// matters — `openServiceByIndex()` there routes by array position, so this
/// order must not change without updating the route mapping). Index 4
/// (tutoring) has no destination screen in the source; `route` is
/// intentionally omitted for it. Ported from acicstance-app's
/// `app/data/fixtures/services.ts`.
final List<Service> services = [
  const Service(
    id: 'printing',
    name: 'Free Printing',
    desc: 'Print your requirements at no extra cost — thesis pages, handouts, and more.',
    route: ServiceRoute.printing,
    iconGrad: (0xFF38C4F0, 0xFF0A6DD8),
    gradLight: (0xFFFCE7F3, 0xFFEDE9FE),
    gradDark: (0xFF1E1730, 0xFF241A38),
    // hasPhoto: true — the source's Free Printing card is photo-backed, but
    // that photo is an inline base64 data URI with no extractable source
    // file (see Service.imageAsset doc comment). Left as a gradient card
    // until a real asset is supplied; the service card widget renders
    // either shape correctly.
  ),
  const Service(
    id: 'schoolSupplies',
    name: 'School Supplies',
    desc: 'Borrow or request everyday supplies when you’re caught without them.',
    route: ServiceRoute.schoolSupplies,
    iconGrad: (0xFF3B82F6, 0xFF6366F1),
    gradLight: (0xFFDBEAFE, 0xFFE0E7FF),
    gradDark: (0xFF131C34, 0xFF171B3E),
    hasPhoto: true,
    imageAsset: 'assets/services/school-supplies.jpg',
  ),
  const Service(
    id: 'hygiene',
    name: 'Hygiene Kits',
    desc: 'Basic hygiene essentials, available when you need them most.',
    route: ServiceRoute.hygiene,
    iconGrad: (0xFF14B8A6, 0xFF22D3EE),
    gradLight: (0xFFCCFBF1, 0xFFDFF7F2),
    gradDark: (0xFF0E2420, 0xFF122A26),
  ),
  const Service(
    id: 'reviewerHub',
    name: 'Reviewer Hub',
    desc: 'Shared reviewers and study materials passed down from past batches.',
    route: ServiceRoute.reviewerHub,
    iconGrad: (0xFFA78BFA, 0xFF7C3AED),
    gradLight: (0xFFEDE9FE, 0xFFF3E8FF),
    gradDark: (0xFF201531, 0xFF251937),
    hasPhoto: true,
    imageAsset: 'assets/services/reviewer-hub.jpg',
  ),
  const Service(
    id: 'tutoring',
    name: 'Student-to-Student Tutoring (CICSTEM Upgrade)',
    desc: 'Get paired with a fellow student for extra help in tough subjects.',
    // No `route` — prototype stub: shows "this screen isn't built yet."
    // (Migration.md rule: preserve explicit stubs, don't invent the
    // destination.)
    iconGrad: (0xFF10B981, 0xFF3B82F6),
    gradLight: (0xFFDCFCE7, 0xFFDBEAFE),
    gradDark: (0xFF102A22, 0xFF142640),
    hasPhoto: true,
    imageAsset: 'assets/services/tutoring.jpg',
  ),
  const Service(
    id: 'academicContest',
    name: 'Academic Contest Support',
    desc: 'Limited financial support for students representing CICS in academic competitions.',
    route: ServiceRoute.academicContest,
    iconGrad: (0xFFFBBF24, 0xFFFB7185),
    gradLight: (0xFFFFEDD5, 0xFFFCE7D6),
    gradDark: (0xFF2A1B10, 0xFF2E1D16),
    hasPhoto: true,
    imageAsset: 'assets/services/academic-contest.jpg',
  ),
  const Service(
    id: 'drrm',
    name: 'DRRM-related Assistance',
    desc: 'Support and resources tied to disaster preparedness and response.',
    route: ServiceRoute.drrm,
    iconGrad: (0xFF0EA5E9, 0xFF22D3EE),
    gradLight: (0xFFE0F2FE, 0xFFCFFAFE),
    gradDark: (0xFF0D2230, 0xFF0F2A36),
    hasPhoto: true,
    imageAsset: 'assets/services/drrm.jpg',
  ),
];
