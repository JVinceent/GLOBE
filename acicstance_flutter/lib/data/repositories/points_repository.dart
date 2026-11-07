import '../../models/models.dart';

/// aCICSt Points: the signed-in student's balance and ledger, plus the
/// rewards catalog and earn rules.
///
/// Backed by `points_ledger` (append-only; balance = sum), `rewards`,
/// `earn_rules` in Supabase (BACKEND.md B6). Redemption is still an
/// explicit stub until B6 — there is deliberately no `redeem()` here yet.
abstract interface class PointsRepository {
  /// Balance and the Rewards screen's summary stats.
  Future<PointsSummary> summary();

  /// Rewards the student can redeem, in display order.
  Future<List<Reward>> rewards();

  /// Ways to earn points, in display order.
  Future<List<EarnRule>> earnRules();

  /// The student's points ledger, most recent first.
  Future<List<PointsHistoryEntry>> history();
}
