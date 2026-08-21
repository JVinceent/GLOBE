import React from 'react';
import { Text, View } from 'react-native';
import { useTheme } from '../../theme';
import type { QueueTicket } from '../../data/types';

interface NowServingCardProps {
  ticket: QueueTicket;
}

/** Ports `.ns-card` ("Now Serving", ~line 1124) — front-end queue simulation
 * only, fixture data (Migration.md Phase 5: "do not invent a live queue
 * backend"). */
export function NowServingCard({ ticket }: NowServingCardProps) {
  const { colors, radii, spacing, shadows, font, fontSize, letterSpacing } = useTheme();

  return (
    <View
      style={{
        marginHorizontal: spacing.xxl,
        marginTop: spacing.sm,
        marginBottom: spacing.lg,
        backgroundColor: colors.surface,
        borderRadius: radii.lg,
        padding: spacing.xl,
        ...shadows.card,
      }}
    >
      <Text
        style={{
          fontFamily: font.interBold,
          fontSize: fontSize.sm,
          color: colors.textTertiary,
          textTransform: 'uppercase',
          letterSpacing: letterSpacing.wider,
          marginBottom: 8,
        }}
      >
        Now Serving
      </Text>
      <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.display, color: colors.textPrimary }}>
        {ticket.nowServingNumber}
      </Text>
      <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.base, color: colors.textSecondary, marginTop: 6 }}>
        Your ticket is{' '}
        <Text style={{ fontFamily: font.interBold, color: colors.blueLight }}>{ticket.myTicketNumber}</Text>
        {` — ${ticket.aheadCount} ticket${ticket.aheadCount === 1 ? '' : 's'} ahead of you`}
      </Text>
    </View>
  );
}
