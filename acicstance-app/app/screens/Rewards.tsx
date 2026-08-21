import React, { useRef } from 'react';
import { LayoutChangeEvent, ScrollView, View } from 'react-native';
import { useReducedMotion } from 'react-native-reanimated';
import { useTheme } from '../theme';
import { Screen } from '../components/Screen';
import {
  redeemOptions,
  earnRules,
  userPoints,
  rewardsStats,
  pointsHistory,
} from '../data/fixtures/rewards';
// Reveal is Phase 4's mount-entrance primitive (app/screens/home/Reveal.tsx),
// reused as-is per Migration.md's "don't duplicate shared components" rule —
// same cross-folder import pattern Phase 5's Inbox already established.
import { Reveal } from './home/Reveal';
import { BalanceCard } from './rewards/BalanceCard';
import { StatsRow } from './rewards/StatsRow';
import { RedeemCard } from './rewards/RedeemCard';
import { EarnCard } from './rewards/EarnCard';
import { PointsLedgerCard } from './rewards/PointsLedgerCard';

/**
 * Phase 6 — Rewards.
 *
 * Ports INDEX.HTML's `#rewardsView` (~line 1164): the points balance hero,
 * lifetime/redeemed/completed stats, a Redeem Points preview grid, the How to
 * Earn rules list, and the Points ledger. Entirely front-end/fixture-driven
 * (`app/data/fixtures/rewards.ts`, ported in Phase 0) — redemption stays the
 * source's explicit prototype stub (a toast, not a transaction) per
 * Migration.md Phase 6's critical distinction.
 */
export function RewardsScreen() {
  const { spacing } = useTheme();
  const reducedMotion = useReducedMotion();
  const scrollRef = useRef<ScrollView>(null);
  const redeemCardY = useRef(0);

  // Mirrors `#redeemPointsQuickBtn`'s `redeemCard.scrollIntoView(...)`
  // (~line 3092) — captured via onLayout since RN has no scrollIntoView.
  const onRedeemCardLayout = (e: LayoutChangeEvent) => {
    redeemCardY.current = e.nativeEvent.layout.y;
  };
  const scrollToRedeemCard = () => {
    scrollRef.current?.scrollTo({ y: redeemCardY.current, animated: !reducedMotion });
  };

  return (
    <Screen scroll scrollRef={scrollRef} edges={['top']} contentStyle={{ paddingTop: spacing.sm, paddingBottom: 110 }}>
      <Reveal delay={0}>
        <BalanceCard points={userPoints} onRedeemPress={scrollToRedeemCard} />
      </Reveal>
      <Reveal delay={70}>
        <StatsRow lifetime={rewardsStats.lifetime} redeemed={rewardsStats.redeemed} completed={rewardsStats.completed} />
      </Reveal>
      {/* onLayout lives on this wrapper, not inside Reveal's children — Reveal's
          Animated.View is the direct flex sibling of every other top-level
          section here, so its onLayout `y` is relative to the ScrollView's
          content root (what scrollTo needs); a listener nested one level
          deeper, inside Reveal's own child, would always report y=0 (relative
          to Reveal itself, since it's that child's only parent). */}
      <View onLayout={onRedeemCardLayout}>
        <Reveal delay={140}>
          <RedeemCard options={redeemOptions} />
        </Reveal>
      </View>
      <Reveal delay={210}>
        <EarnCard rules={earnRules} />
      </Reveal>
      <Reveal delay={280}>
        <PointsLedgerCard entries={pointsHistory} />
      </Reveal>
    </Screen>
  );
}
