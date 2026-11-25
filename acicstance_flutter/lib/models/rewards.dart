/// Rewards (Phase 6). Redemption is an explicit prototype stub — see the
/// `invPerformAction`-equivalent `showToast('... this screen isn't built
/// yet.')` in the source. Ported from acicstance-app's `app/data/types.ts`.
library;

/// The student's points position: current balance plus the Rewards
/// screen's lifetime/redeemed/completed stats. In the backend (B6) the
/// balance is the sum of the points ledger, never a stored column.
class PointsSummary {
  const PointsSummary({
    required this.balance,
    required this.lifetime,
    required this.redeemed,
    required this.completedRequests,
  });

  final int balance;
  final int lifetime;
  final int redeemed;
  final int completedRequests;
}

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
