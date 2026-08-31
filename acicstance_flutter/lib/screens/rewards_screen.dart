import 'package:flutter/material.dart';
import '../data/fixtures/rewards.dart' as rewards_fixture;
import '../theme/app_theme.dart';
import '../widgets/screen.dart';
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
/// `app/screens/Rewards.tsx`. Entirely front-end/fixture-driven
/// (`lib/data/fixtures/rewards.dart`, ported in Phase 0) — redemption stays
/// the source's explicit prototype stub (a toast, not a transaction) per
/// Migration.md Phase 6's critical distinction.
///
/// [Reveal] is Phase 4's mount-entrance primitive (screens/home/reveal.dart)
/// — reused as-is rather than duplicated, per Migration.md's "don't
/// duplicate shared components" rule.
class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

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

  @override
  Widget build(BuildContext context) {
    return Screen(
      scroll: true,
      bottom: false,
      padding: EdgeInsets.only(top: AppSpacing.sm, bottom: 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Reveal(
            child: BalanceCard(points: rewards_fixture.userPoints, onRedeemPress: _scrollToRedeemCard),
          ),
          Reveal(
            delay: 70,
            child: StatsRow(
              lifetime: rewards_fixture.RewardsStats.lifetime,
              redeemed: rewards_fixture.RewardsStats.redeemed,
              completed: rewards_fixture.RewardsStats.completed,
            ),
          ),
          Reveal(
            delay: 140,
            child: KeyedSubtree(
              key: _redeemCardKey,
              child: RedeemCard(options: rewards_fixture.redeemOptions),
            ),
          ),
          Reveal(
            delay: 210,
            child: EarnCard(rules: rewards_fixture.earnRules),
          ),
          Reveal(
            delay: 280,
            child: PointsLedgerCard(entries: rewards_fixture.pointsHistory),
          ),
        ],
      ),
    );
  }
}
