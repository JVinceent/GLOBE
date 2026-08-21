import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import Svg, { Path } from 'react-native-svg';
import { useTheme } from '../../theme';
import { StatusPill } from '../../components/StatusPill';
import type { InventorySummary } from '../../data/types';

interface SummaryCardProps {
  summary: InventorySummary;
  onPress: () => void;
}

/** Ports `summaryCardHtml()`/`.inv-summary-card` (~line 3332) — the single
 * big CTA card `slots`/`application` categories show instead of an item
 * list (e.g. "Printing Slots", "Academic Contest Support"). Tapping it
 * opens Item Detail with a synthesized item built from this summary
 * (`Object.assign({name:summary.title,...}, summary)` in the source,
 * ~line 3374/3380) — see `ItemDetail.tsx`. */
export function SummaryCard({ summary, onPress }: SummaryCardProps) {
  const { colors, radii, spacing, shadows, font, fontSize } = useTheme();

  return (
    <Pressable
      onPress={onPress}
      style={[shadows.card, { backgroundColor: colors.surface, borderRadius: radii.md, padding: spacing.xl }]}
    >
      <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.xl, color: colors.textPrimary, marginBottom: 8 }}>
        {summary.title}
      </Text>
      <StatusPill {...summary.status} />
      <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.base, color: colors.textSecondary, marginTop: 8, lineHeight: fontSize.base * 1.45 }}>
        {summary.sub}
      </Text>
      <View style={[styles.cta, { marginTop: 12 }]}>
        <Text style={{ fontFamily: font.interBold, fontSize: fontSize.base, color: colors.blueLight }}>{summary.action}</Text>
        <Svg width={12} height={12} viewBox="0 0 24 24" fill="none" stroke={colors.blueLight} strokeWidth={3}>
          <Path d="M5 12h14M13 6l6 6-6 6" strokeLinecap="round" strokeLinejoin="round" />
        </Svg>
      </View>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  cta: { flexDirection: 'row', alignItems: 'center', gap: 4 },
});
