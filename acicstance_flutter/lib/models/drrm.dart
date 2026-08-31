/// DRRM-Related Assistance (Phase 14). "Action-first": the emergency CTA and
/// notice render above everything else; Quick Actions are explicit prototype
/// stubs (toast only, no destination screens) — do not build real screens
/// for them. The resource grid is a plain reference list, not another cart.
/// Ported from acicstance-app's `app/data/types.ts`.
library;

class QuickActionItem {
  const QuickActionItem({required this.label, required this.icon});

  final String label;
  final String icon;
}

class DrrmResourceItem {
  const DrrmResourceItem({required this.name, required this.icon});

  final String name;
  final String icon;
}
