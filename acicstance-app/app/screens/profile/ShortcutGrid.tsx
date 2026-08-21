import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import Animated, { useAnimatedStyle, useSharedValue, withTiming } from 'react-native-reanimated';
import { useTheme } from '../../theme';
import { StarIcon } from '../home/icons';
import { HistoryIcon } from './icons';

interface ShortcutGridProps {
  points: number;
  onRewardsPress: () => void;
  onHistoryPress: () => void;
}

/** Ports `.profile-grid` (~line 1217) — the two `.profile-mini` shortcut
 * buttons: current points balance -> Rewards tab, and Transactions -> Inbox
 * tab (both just forward to the matching bottom-nav tab in the source,
 * ~line 2095-2096). */
export function ShortcutGrid({ points, onRewardsPress, onHistoryPress }: ShortcutGridProps) {
  return (
    <View style={styles.row}>
      <ShortcutTile
        icon={(color) => <StarIcon color={color} size={20} />}
        title={`${points.toLocaleString()} pts`}
        subtitle="View Rewards"
        onPress={onRewardsPress}
      />
      <ShortcutTile
        icon={(color) => <HistoryIcon color={color} size={20} />}
        title="Transactions"
        subtitle="See history"
        onPress={onHistoryPress}
      />
    </View>
  );
}

function ShortcutTile({
  icon,
  title,
  subtitle,
  onPress,
}: {
  icon: (color: string) => React.ReactNode;
  title: string;
  subtitle: string;
  onPress: () => void;
}) {
  const { colors, radii, spacing, shadows, font, fontSize } = useTheme();
  const scale = useSharedValue(1);
  const animatedStyle = useAnimatedStyle(() => ({ transform: [{ scale: scale.value }] }));

  return (
    <Pressable
      style={styles.tileWrap}
      onPress={onPress}
      onPressIn={() => (scale.value = withTiming(0.98, { duration: 100 }))}
      onPressOut={() => (scale.value = withTiming(1, { duration: 120 }))}
    >
      <Animated.View
        style={[animatedStyle, shadows.card, { backgroundColor: colors.surface, borderRadius: radii.md, padding: spacing.lg }]}
      >
        {icon(colors.blueLight)}
        <Text style={{ fontFamily: font.interBold, fontSize: fontSize.md, color: colors.textPrimary, marginTop: 8 }}>
          {title}
        </Text>
        <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.sm, color: colors.textSecondary }}>
          {subtitle}
        </Text>
      </Animated.View>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  row: { flexDirection: 'row', gap: 10 },
  tileWrap: { flex: 1 },
});
