/// Academic Contest Support (Phase 14). Explicitly informational per
/// Migration.md: no quantity, no cart, no tracking — a static list plus one
/// request action, deliberately NOT another inventory workflow. Ported from
/// acicstance-app's `app/data/types.ts`.
library;

class SupportItem {
  const SupportItem({required this.name, required this.desc, required this.icon});

  final String name;
  final String desc;

  /// Icon key into the shared support/DRRM icon set (SS_ICON in the source).
  final String icon;
}
