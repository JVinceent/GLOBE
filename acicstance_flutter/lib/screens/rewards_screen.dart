import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/repositories/points_repository.dart';
import '../models/models.dart';
import '../widgets/load_builder.dart';
import '../widgets/screen.dart';
import '../widgets/tab_header.dart';
import 'home/reveal.dart';
import 'rewards/balance_card.dart';
import 'rewards/earn_card.dart';
import 'rewards/points_ledger_card.dart';
import 'rewards/redeem_card.dart';
import 'rewards/stats_row.dart';

/// Phase 6 — Rewards.
///
/// Ports INDEX.HTML's `#rewardsView` (~line 1164): the points balance hero,
/// lifetime/redeemed/completed stats, a Redeem Points preview grid, the How
/// to Earn rules list, and the Points ledger, via acicstance-app's
/// `app/screens/Rewards.tsx`. Data comes from [PointsRepository]
/// (fixtures until BACKEND.md B6) — redemption stays
/// the source's explicit prototype stub (a toast, not a transaction) per
/// Migration.md Phase 6's critical distinction.
///
/// [Reveal] is Phase 4's mount-entrance primitive (screens/home/reveal.dart)
/// — reused as-is rather than duplicated, per Migration.md's "don't
/// duplicate shared components" rule.
class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key, this.onTapNotifications});

  final VoidCallback? onTapNotifications;

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

typedef _RewardsData = ({
  PointsSummary summary,
  List<Reward> rewards,
  List<EarnRule> earnRules,
  List<PointsHistoryEntry> history,
});

class _RewardsScreenState extends State<RewardsScreen> {
  final _redeemCardKey = GlobalKey();

  // Mirrors `#redeemPointsQuickBtn`'s `redeemCard.scrollIntoView(...)`
  // (~line 3092 of INDEX.HTML) — Flutter's `Scrollable.ensureVisible` is the
  // idiomatic equivalent of RN's manual onLayout-y + scrollTo dance (no
  // layout-offset bookkeeping needed).
  void _scrollToRedeemCard() {
    final context = _redeemCardKey.currentContext;
    if (context == null) return;
    final reducedMotion = MediaQuery.of(context).disableAnimations;
    Scrollable.ensureVisible(
      context,
      duration: reducedMotion ? Duration.zero : const Duration(milliseconds: 320),
      curve: Curves.easeOut,
    );
  }

  Future<_RewardsData> _load() async {
    final repo = context.read<PointsRepository>();
    final (summary, rewards, earnRules, history) =
        await (repo.summary(), repo.rewards(), repo.earnRules(), repo.history()).wait;
    return (summary: summary, rewards: rewards, earnRules: earnRules, history: history);
  }

  @override
  Widget build(BuildContext context) {
    return Screen(
      scroll: true,
      bottom: false,
      padding: const EdgeInsets.only(bottom: 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TabHeader(onTapNotifications: widget.onTapNotifications),
          LoadBuilder<_RewardsData>(load: _load, builder: _buildLoaded),
        ],
      ),
    );
  }

  Widget _buildLoaded(BuildContext context, _RewardsData data) {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Reveal(
            child: BalanceCard(points: data.summary.balance, onRedeemPress: _scrollToRedeemCard),
          ),
          Reveal(
            delay: 70,
            child: StatsRow(
              lifetime: data.summary.lifetime,
              redeemed: data.summary.redeemed,
              completed: data.summary.completedRequests,
            ),
          ),
          Reveal(
            delay: 140,
            child: KeyedSubtree(
              key: _redeemCardKey,
              child: RedeemCard(options: data.rewards),
            ),
          ),
          Reveal(
            delay: 210,
            child: EarnCard(rules: data.earnRules),
          ),
          Reveal(
            delay: 280,
            child: PointsLedgerCard(entries: data.history),
          ),
        ],
    );
  }
}
