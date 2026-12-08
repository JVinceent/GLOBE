import 'package:supabase_flutter/supabase_flutter.dart';

import '../repositories/referrals_repository.dart';
import 'supabase_errors.dart';

class SupabaseReferralsRepository implements ReferralsRepository {
  const SupabaseReferralsRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<ReferralOverview> overview() async {
    final row = await guardRequest(() => _client.rpc<Map<String, dynamic>>('my_referral_overview'));
    return ReferralOverview(
      joined: row['joined'] as int,
      pointsEarned: row['points_earned'] as int,
      entries: [
        for (final entry in (row['recent'] as List).cast<Map<String, dynamic>>())
          ReferralEntry(
            maskedEmail: entry['masked_email'] as String?,
            createdAt: DateTime.parse(entry['created_at'] as String),
            completed: entry['completed'] as bool,
          ),
      ],
    );
  }
}
