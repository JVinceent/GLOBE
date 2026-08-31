/// Rewards (Phase 6). Redemption is an explicit prototype stub — see the
/// `invPerformAction`-equivalent `showToast('... this screen isn't built
/// yet.')` in the source. Ported from acicstance-app's `app/data/types.ts`.
library;

class Reward {
  const Reward({required this.id, required this.name, required this.costPts});

  final String id;
  final String name;
  final int costPts;
}

class EarnRule {
  const EarnRule({required this.id, required this.name, required this.pts});

  final String id;
  final String name;
  final String pts;
}

class PointsHistoryEntry {
  const PointsHistoryEntry({
    required this.id,
    required this.name,
    required this.sub,
    required this.delta,
    required this.positive,
  });

  final String id;
  final String name;
  final String sub;
  final String delta;
  final bool positive;
}
