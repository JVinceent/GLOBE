import React, { useState } from 'react';
import { LayoutChangeEvent, Pressable, StyleSheet, Text, View } from 'react-native';
import Svg, { Path } from 'react-native-svg';
import Animated, { Easing, useAnimatedStyle, useSharedValue, withTiming } from 'react-native-reanimated';
import { useTheme } from '../../theme';
import { EmptyState } from '../../components/EmptyState';
import type { Transaction } from '../../data/types';

interface TransactionHistoryProps {
  defaultItems: Transaction[];
  moreItems: Transaction[];
}

/** Ports `.tx-history` + `renderTx()`/the `#txToggle` handler (~line 3024).
 * "View all" reveals `moreItems` with a max-height expand + staggered
 * fade-in; the toggle label swaps to "Show less " (source's own trailing
 * space, kept verbatim) and its chevron rotates 180deg. */
export function TransactionHistory({ defaultItems, moreItems }: TransactionHistoryProps) {
  const { colors, radii, spacing, shadows, font, fontSize } = useTheme();
  const [expanded, setExpanded] = useState(false);
  const height = useSharedValue(0);
  const measured = useSharedValue(0);
  const chevronRotate = useSharedValue(0);

  const onMoreLayout = (e: LayoutChangeEvent) => {
    measured.value = e.nativeEvent.layout.height;
  };

  const toggle = () => {
    const next = !expanded;
    setExpanded(next);
    chevronRotate.value = withTiming(next ? 1 : 0, { duration: 250 });
    height.value = withTiming(next ? measured.value : 0, { duration: 400, easing: Easing.out(Easing.cubic) });
  };

  const heightStyle = useAnimatedStyle(() => ({ height: height.value }));
  const chevronStyle = useAnimatedStyle(() => ({ transform: [{ rotate: `${chevronRotate.value * 180}deg` }] }));

  const isEmpty = defaultItems.length === 0 && moreItems.length === 0;

  return (
    <View
      style={{
        marginHorizontal: spacing.xxl,
        marginBottom: spacing.lg,
        backgroundColor: colors.surface,
        borderRadius: radii.lg,
        padding: spacing.xl,
        paddingBottom: spacing.sm,
        ...shadows.card,
      }}
    >
      <View style={[styles.header, { borderBottomColor: colors.border, paddingBottom: spacing.lg }]}>
        <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.xl - 3, color: colors.textPrimary }}>
          Transaction History
        </Text>
        {moreItems.length > 0 ? (
          <Pressable onPress={toggle} style={styles.toggle} hitSlop={8}>
            <Text style={{ fontFamily: font.interBold, fontSize: fontSize.sm, color: colors.blueLight }}>
              {expanded ? 'Show less ' : 'View all '}
            </Text>
            <Animated.View style={chevronStyle}>
              <Svg width={13} height={13} viewBox="0 0 24 24" fill="none" stroke={colors.blueLight} strokeWidth={2.5}>
                <Path d="M6 9l6 6 6-6" strokeLinecap="round" strokeLinejoin="round" />
              </Svg>
            </Animated.View>
          </Pressable>
        ) : null}
      </View>

      {isEmpty ? (
        <View style={{ paddingVertical: spacing.xl }}>
          <EmptyState title="No transactions yet" subtitle="Completed and queued requests will show up here." />
        </View>
      ) : (
        <>
          <View>
            {defaultItems.map((tx, i) => (
              <TxRow key={tx.id} tx={tx} isLast={i === defaultItems.length - 1 && moreItems.length === 0} />
            ))}
          </View>
          <Animated.View style={[styles.moreClip, heightStyle]}>
            <View onLayout={onMoreLayout} style={styles.moreInner}>
              {moreItems.map((tx, i) => (
                <TxRow key={tx.id} tx={tx} isLast={i === moreItems.length - 1} />
              ))}
            </View>
          </Animated.View>
        </>
      )}
    </View>
  );
}

/** Status dot+label color, ~line 543. `pending` is a fixed amber
 * (`#fbbf24`) in the source — NOT the theme's `--warning` token — so it's
 * hardcoded here too rather than mapped to `colors.warning`. */
function statusColor(status: Transaction['status'], blueLight: string, success: string) {
  if (status === 'completed') return success;
  if (status === 'queue') return blueLight;
  return '#fbbf24';
}

function TxRow({ tx, isLast }: { tx: Transaction; isLast: boolean }) {
  const { colors, spacing, font, fontSize } = useTheme();
  const [month, day] = tx.date.split(' ');
  const color = statusColor(tx.status, colors.blueLight, colors.success);

  return (
    <View
      style={[styles.row, { paddingVertical: spacing.lg }, !isLast && { borderBottomWidth: 1, borderBottomColor: colors.border }]}
    >
      <View style={styles.dateBadge}>
        <Text style={{ fontFamily: font.interBold, fontSize: 9.5, color: colors.textTertiary, textTransform: 'uppercase' }}>
          {month}
        </Text>
        <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.lg, color: colors.textPrimary, marginTop: 1 }}>
          {day}
        </Text>
      </View>
      <View style={styles.left}>
        <Text style={{ fontFamily: font.interBold, fontSize: fontSize.md, color: colors.textPrimary }}>{tx.name}</Text>
        <Text style={{ fontFamily: font.interSemiBold, fontSize: 10.5, color: colors.textTertiary }}>{tx.id}</Text>
      </View>
      <View style={styles.right}>
        <Text style={{ fontFamily: font.interBold, fontSize: fontSize.sm, color: colors.textSecondary }}>{tx.pts}</Text>
        <View style={styles.statusRow}>
          <View style={[styles.statusDot, { backgroundColor: color }]} />
          <Text style={{ fontFamily: font.interBold, fontSize: fontSize.sm, color }}>{tx.label}</Text>
        </View>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  header: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', borderBottomWidth: 1, marginBottom: 2 },
  toggle: { flexDirection: 'row', alignItems: 'center', gap: 3 },
  moreClip: { overflow: 'hidden' },
  moreInner: { position: 'absolute', left: 0, right: 0, top: 0, paddingTop: 8 },
  row: { flexDirection: 'row', alignItems: 'center', gap: 12 },
  dateBadge: { width: 38, alignItems: 'center' },
  left: { flex: 1, minWidth: 0, gap: 2 },
  right: { alignItems: 'flex-end', gap: 5 },
  statusRow: { flexDirection: 'row', alignItems: 'center', gap: 5 },
  statusDot: { width: 6, height: 6, borderRadius: 3 },
});
