/// Per-service look and in-app destination, keyed by service id.
///
/// The database (`services` table) owns the text — name, description, order,
/// whether it's active. How a service LOOKS (gradients, bundled photo) and
/// which screen it OPENS are app concerns, so they ship with the app
/// (BACKEND.md §3.2). A service id the app doesn't know yet falls back to
/// [defaultServiceStyle] and shows the "isn’t built yet" toast.
library;

import '../models/service.dart';

class ServiceStyle {
  const ServiceStyle({
    this.route,
    required this.iconGrad,
    required this.gradLight,
    required this.gradDark,
    this.imageAsset,
  });

  final ServiceRoute? route;
  final (int, int) iconGrad;
  final (int, int) gradLight;
  final (int, int) gradDark;
  final String? imageAsset;

  bool get hasPhoto => imageAsset != null;
}

const defaultServiceStyle = ServiceStyle(
  iconGrad: (0xFF38C4F0, 0xFF0A6DD8),
  gradLight: (0xFFDBEAFE, 0xFFE0E7FF),
  gradDark: (0xFF131C34, 0xFF171B3E),
);

const Map<String, ServiceStyle> serviceStyles = {
  'printing': ServiceStyle(
    route: ServiceRoute.printing,
    iconGrad: (0xFF38C4F0, 0xFF0A6DD8),
    gradLight: (0xFFFCE7F3, 0xFFEDE9FE),
    gradDark: (0xFF1E1730, 0xFF241A38),
    imageAsset: 'assets/services/printing.jpg',
  ),
  'schoolSupplies': ServiceStyle(
    route: ServiceRoute.schoolSupplies,
    iconGrad: (0xFF3B82F6, 0xFF6366F1),
    gradLight: (0xFFDBEAFE, 0xFFE0E7FF),
    gradDark: (0xFF131C34, 0xFF171B3E),
    imageAsset: 'assets/services/school-supplies.jpg',
  ),
  'hygiene': ServiceStyle(
    route: ServiceRoute.hygiene,
    iconGrad: (0xFF14B8A6, 0xFF22D3EE),
    gradLight: (0xFFCCFBF1, 0xFFDFF7F2),
    gradDark: (0xFF0E2420, 0xFF122A26),
    imageAsset: 'assets/services/hygiene.jpg',
  ),
  'reviewerHub': ServiceStyle(
    route: ServiceRoute.reviewerHub,
    iconGrad: (0xFFA78BFA, 0xFF7C3AED),
    gradLight: (0xFFEDE9FE, 0xFFF3E8FF),
    gradDark: (0xFF201531, 0xFF251937),
    imageAsset: 'assets/services/reviewer-hub.jpg',
  ),
  'tutoring': ServiceStyle(
    route: ServiceRoute.tutoring,
    iconGrad: (0xFF10B981, 0xFF3B82F6),
    gradLight: (0xFFDCFCE7, 0xFFDBEAFE),
    gradDark: (0xFF102A22, 0xFF142640),
    imageAsset: 'assets/services/tutoring.jpg',
  ),
  'academicContest': ServiceStyle(
    route: ServiceRoute.academicContest,
    iconGrad: (0xFFFBBF24, 0xFFFB7185),
    gradLight: (0xFFFFEDD5, 0xFFFCE7D6),
    gradDark: (0xFF2A1B10, 0xFF2E1D16),
    imageAsset: 'assets/services/academic-contest.jpg',
  ),
  'drrm': ServiceStyle(
    route: ServiceRoute.drrm,
    iconGrad: (0xFF0EA5E9, 0xFF22D3EE),
    gradLight: (0xFFE0F2FE, 0xFFCFFAFE),
    gradDark: (0xFF0D2230, 0xFF0F2A36),
    imageAsset: 'assets/services/drrm.jpg',
  ),
};

/// Builds a [Service] from database text plus the app-side style.
Service styledService({required String id, required String name, required String description}) {
  final style = serviceStyles[id] ?? defaultServiceStyle;
  return Service(
    id: id,
    name: name,
    desc: description,
    route: style.route,
    iconGrad: style.iconGrad,
    gradLight: style.gradLight,
    gradDark: style.gradDark,
    hasPhoto: style.hasPhoto,
    imageAsset: style.imageAsset,
  );
}
