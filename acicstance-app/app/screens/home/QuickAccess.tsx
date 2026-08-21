import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { useTheme } from '../../theme';
import { quickAccessIcons } from './icons';

interface QuickAccessProps {
  onInventory: () => void;
  onRewardHistory: () => void;
  onFaqs: () => void;
}

/** Ports `#quickAccessGrid` (~line 1085) — utility shortcuts only (Inventory,
 * Reward History, FAQs), not another services list. */
export function QuickAccess({ onInventory, onRewardHistory, onFaqs }: QuickAccessProps) {
  const { colors, spacing, radii, shadows, font, fontSize } = useTheme();
  const icons = quickAccessIcons(colors.blueLight);

  const items: { key: string; label: string; icon: React.ReactNode; onPress: () => void }[] = [
    { key: 'inventory', label: 'Inventory', icon: icons.inventory, onPress: onInventory },
    { key: 'rewardHistory', label: 'Reward History', icon: icons.rewardHistory, onPress: onRewardHistory },
    { key: 'faqs', label: 'FAQs', icon: icons.faqs, onPress: onFaqs },
  ];

  return (
    <View style={[styles.grid, { paddingHorizontal: spacing.xxl, marginBottom: spacing.xl }]}>
      {items.map((item) => (
        <Pressable
          key={item.key}
          onPress={item.onPress}
          style={[
            styles.card,
            shadows.card,
            { backgroundColor: colors.surface, borderRadius: radii.md, paddingVertical: spacing.lg },
          ]}
        >
          {item.icon}
          <Text
            style={{
              fontFamily: font.poppinsBold,
              fontSize: fontSize.sm,
              color: colors.textPrimary,
              textAlign: 'center',
              lineHeight: fontSize.sm * 1.25,
              marginTop: 9,
            }}
          >
            {item.label}
          </Text>
        </Pressable>
      ))}
    </View>
  );
}

const styles = StyleSheet.create({
  grid: { flexDirection: 'row', gap: 10 },
  card: { flex: 1, alignItems: 'center', justifyContent: 'center', paddingHorizontal: 6 },
});
