import type { EarnRule, PointsHistoryEntry, Reward } from '../types';

/** Ported from `redeemOptions` in INDEX.HTML. Redemption itself stays a prototype
 * stub — tapping any of these (or the Redeem Points CTA) shows a "this screen isn't
 * built yet." toast in the source. Do not wire this to a real transaction (Migration.md
 * Phase 6's critical distinction). */
export const redeemOptions: Reward[] = [
  { id: 'load-10', name: '₱10 Globe Load', costPts: 100 },
  { id: 'load-30', name: '₱30 Globe Load', costPts: 300 },
  { id: 'data-1gb', name: '1GB Globe Data', costPts: 200 },
  { id: 'printing-5pp', name: 'Printing Services (5pp)', costPts: 50 },
];

/** Ported from `earnRules` in INDEX.HTML. */
export const earnRules: EarnRule[] = [
  { id: 'printing', name: 'Complete a printing request', pts: '+5 pts' },
  { id: 'wifi', name: 'Claim one-time WiFi access', pts: '+8 pts' },
  { id: 'binding', name: 'Thesis binding service', pts: '+15 pts' },
  { id: 'referral', name: 'Refer a classmate', pts: '+50 pts' },
  { id: 'signup', name: 'First-time sign-up', pts: '+10 pts' },
];

/** Current balance shown on Home/Rewards (`userPoints` in the source). */
export const userPoints = 1240;

/** Rewards summary stats (.rw-stats in the source). */
export const rewardsStats = {
  lifetime: 3850,
  redeemed: 2610,
  completed: 24,
};

/** Ported from `history` (the Points ledger list) in INDEX.HTML. */
export const pointsHistory: PointsHistoryEntry[] = [
  { id: 'h1', name: 'Printing request completed', sub: 'Aug 19 · Bal 1,240', delta: '+5', positive: true },
  { id: 'h2', name: 'School supply pickup', sub: 'Aug 17 · Bal 1,235', delta: '+3', positive: true },
  { id: 'h3', name: 'Referral bonus — Maria Santos', sub: 'Aug 14 · Bal 1,232', delta: '+50', positive: true },
  { id: 'h4', name: 'One-time WiFi access claimed', sub: 'Aug 10 · Bal 1,182', delta: '+8', positive: true },
  { id: 'h5', name: 'Redeemed — ₱30 Globe load', sub: 'Aug 05 · Bal 1,174', delta: '−30', positive: false },
  { id: 'h6', name: 'Hygiene kit pickup', sub: 'Jul 28 · Bal 1,204', delta: '+2', positive: true },
  { id: 'h7', name: 'Thesis binding completed', sub: 'Jul 22 · Bal 1,202', delta: '+15', positive: true },
];
