import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../models/service.dart';
import '../widgets/app_dialog.dart';
import 'app_router.dart';

/// Ports the source's `openServiceByIndex()` (~line 1887 of INDEX.HTML) —
/// ONE function called identically from the Home carousel's card tap AND
/// the "All Services" directory row tap, so a service always resolves to
/// the same destination no matter which entry point opened it (Migration.md
/// Phase 8's critical behavior), via acicstance-app's
/// `app/navigation/openService.ts`. Both `HomeScreen` and (Phase 8)
/// `ServicesDirectoryScreen` call the SAME implementation rather than two
/// copies that could drift.
///
/// The `fromHome: true` query param passed for Hygiene/ReviewerHub/
/// AcademicContest/Drrm is not a "which entry point" flag — the source's own
/// `openServiceByIndex()` passes the same fixed `true` unconditionally from
/// both call sites, so this helper does too.
void openService(BuildContext context, Service service) {
  final route = service.route;
  if (route == null) {
    showUnavailableFeature(context, service.name);
    return;
  }
  switch (route) {
    case ServiceRoute.printing:
      context.push(AppRoutes.printing);
      return;
    case ServiceRoute.schoolSupplies:
      context.push(AppRoutes.schoolSupplies);
      return;
    case ServiceRoute.hygiene:
      context.push('${AppRoutes.hygiene}?fromHome=true');
      return;
    case ServiceRoute.reviewerHub:
      context.push('${AppRoutes.reviewerHub}?fromHome=true');
      return;
    case ServiceRoute.tutoring:
      context.push(AppRoutes.tutoring);
      return;
    case ServiceRoute.academicContest:
      context.push('${AppRoutes.academicContest}?fromHome=true');
      return;
    case ServiceRoute.drrm:
      context.push('${AppRoutes.drrm}?fromHome=true');
      return;
  }
}
