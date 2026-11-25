import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../models/models.dart';
import '../repositories/points_repository.dart';
import 'supabase_errors.dart';

/// Read-only [PointsRepository] over `points_ledger` (migration 0005) and the
/// catalog's `rewards` / `earn_rules`. Arrived early with B3 so completed
/// print jobs show their points; redemption, referral and sign-up points are
/// still B6.
class SupabasePointsRepository implements PointsRepository {
  SupabasePointsRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  Future<PointsSummary> summary() async {
    if (_client.auth.currentUser == null) {
      return const PointsSummary(balance: 0, lifetime: 0, redeemed: 0, completedRequests: 0);
    }
    final r = await guardRequest(() => _client.rpc<Map<String, dynamic>>('my_points_summary'));
    return PointsSummary(
      balance: (r['balance'] as num).toInt(),
      lifetime: (r['lifetime'] as num).toInt(),
      redeemed: (r['redeemed'] as num).toInt(),
      completedRequests: (r['completed_requests'] as num).toInt(),
    );
  }

  @override
  Future<List<Reward>> rewards() async {
    final rows = await guardRequest(
      () => _client.from('rewards').select('id, name, cost_points').order('sort', ascending: true),
    );
    return [
      for (final r in rows) Reward(id: r['id'] as String, name: r['name'] as String, costPts: r['cost_points'] as int),
    ];
  }

  @override
  Future<List<EarnRule>> earnRules() async {
    final rows = await guardRequest(
      () => _client.from('earn_rules').select('id, name, points').order('sort', ascending: true),
    );
    return [
      for (final r in rows) EarnRule(id: r['id'] as String, name: r['name'] as String, pts: '+${r['points']} pts'),
    ];
  }

  @override
  Future<List<PointsHistoryEntry>> history() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return const [];
    final rows = await guardRequest(
      () => _client
          .from('points_ledger')
          .select('id, delta, reason, note, created_at, request:requests(ref_code, service:services(name), category:inventory_categories(name))')
          .eq('user_id', uid)
          .order('created_at', ascending: false)
          .limit(50),
    );
    return [
      for (final r in rows)
        PointsHistoryEntry(
          id: '${r['id']}',
          name: _name(r),
          sub: _sub(r),
          delta: (r['delta'] as int) > 0 ? '+${r['delta']}' : '−${-(r['delta'] as int)}',
          positive: (r['delta'] as int) > 0,
        ),
    ];
  }

  static String _name(Map<String, dynamic> r) {
    final request = r['request'] as Map?;
    final service = ((request?['category'] as Map?)?['name'] ?? (request?['service'] as Map?)?['name']) as String?;
    return switch (r['reason']) {
      'request_completed' => '${service ?? 'Request'} completed',
      'referral' => 'Referral bonus',
      'signup' => 'First-time sign-up',
      'redemption' => (r['note'] as String?) ?? 'Redeemed reward',
      _ => (r['note'] as String?) ?? 'Points adjustment',
    };
  }

  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  /// "Aug 19 · TXN-0012"
  static String _sub(Map<String, dynamic> r) {
    final d = DateTime.parse(r['created_at'] as String).toLocal();
    final date = '${_months[d.month - 1]} ${d.day.toString().padLeft(2, '0')}';
    final ref = (r['request'] as Map?)?['ref_code'] as String?;
    return ref == null ? date : '$date · $ref';
  }
}
