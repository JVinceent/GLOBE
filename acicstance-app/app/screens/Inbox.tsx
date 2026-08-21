import React from 'react';
import { View } from 'react-native';
import { useTheme } from '../theme';
import { Screen } from '../components/Screen';
import { Button } from '../components/Button';
import { showToast } from '../state/toastStore';
import { queueTicket, txDefault, txMore } from '../data/fixtures/transactions';
// Reveal is Phase 4's mount-entrance primitive (app/screens/home/Reveal.tsx).
// Reused as-is rather than duplicated — see Migration.md's "don't duplicate
// shared components" rule — without promoting it out of app/screens/home
// this phase, to avoid touching already-completed Phase 4 files.
import { Reveal } from './home/Reveal';
import { NowServingCard } from './inbox/NowServingCard';
import { ProgressCard } from './inbox/ProgressCard';
import { TransactionHistory } from './inbox/TransactionHistory';

/**
 * Phase 5 — Notifications, Queue & Transaction History.
 *
 * Ports INDEX.HTML's `#notificationsView` (~line 1122): the "Now Serving"
 * queue ticket, its progress tracker, and Transaction History with its
 * View all/Show less toggle. Entirely front-end simulation over fixture
 * data (`app/data/fixtures/transactions.ts`, ported in Phase 0) — there is
 * no live queue backend, matching Migration.md Phase 5 exactly.
 */
export function InboxScreen() {
  const { spacing } = useTheme();

  return (
    <Screen scroll edges={['top']} contentStyle={{ paddingTop: spacing.sm, paddingBottom: 110 }}>
      <Reveal delay={0}>
        <NowServingCard ticket={queueTicket} />
      </Reveal>
      <Reveal delay={60}>
        <ProgressCard waitLabel={queueTicket.waitMinutesLabel} stages={queueTicket.stages} />
      </Reveal>
      <Reveal delay={120}>
        <View style={{ marginHorizontal: spacing.xxl, marginBottom: spacing.lg }}>
          <Button
            label="Add Transaction"
            onPress={() => showToast('Add Transaction — this screen isn’t built yet.')}
          />
        </View>
      </Reveal>
      <Reveal delay={180}>
        <TransactionHistory defaultItems={txDefault} moreItems={txMore} />
      </Reveal>
    </Screen>
  );
}
