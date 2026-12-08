class ReferralEntry {
  const ReferralEntry({required this.maskedEmail, required this.createdAt, required this.completed});

  final String? maskedEmail;
  final DateTime createdAt;
  final bool completed;
}

class ReferralOverview {
  const ReferralOverview({required this.joined, required this.pointsEarned, required this.entries});

  final int joined;
  final int pointsEarned;
  final List<ReferralEntry> entries;

  /// Every account that signed up with the code, confirmed or not. Link shares
  /// themselves aren't tracked.
  int get invited => entries.length;
}

abstract interface class ReferralsRepository {
  Future<ReferralOverview> overview();
}
