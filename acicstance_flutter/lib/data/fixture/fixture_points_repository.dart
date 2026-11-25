import '../../models/models.dart';
import '../fixture_data/rewards.dart' as rewards_fixture;
import '../repositories/points_repository.dart';

/// [PointsRepository] over the local fixtures.
class FixturePointsRepository implements PointsRepository {
  const FixturePointsRepository();

  @override
  Future<PointsSummary> summary() async => const PointsSummary(
    balance: rewards_fixture.userPoints,
    lifetime: rewards_fixture.RewardsStats.lifetime,
    redeemed: rewards_fixture.RewardsStats.redeemed,
    completedRequests: rewards_fixture.RewardsStats.completed,
  );

  @override
  Future<List<Reward>> rewards() async => rewards_fixture.redeemOptions;

  @override
  Future<List<EarnRule>> earnRules() async => rewards_fixture.earnRules;

  @override
  Future<List<PointsHistoryEntry>> history() async =>
      rewards_fixture.pointsHistory;
}
