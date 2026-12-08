import '../repositories/referrals_repository.dart';

class FixtureReferralsRepository implements ReferralsRepository {
  const FixtureReferralsRepository();

  @override
  Future<ReferralOverview> overview() async => const ReferralOverview(joined: 0, pointsEarned: 0, entries: []);
}
