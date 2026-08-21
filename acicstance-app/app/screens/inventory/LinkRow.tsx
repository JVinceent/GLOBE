import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { useTheme } from '../../theme';
import { ChatIcon } from '../profile/icons';
import { ChevronRightIcon } from '../home/icons';
import type { InventoryLink } from '../../data/types';

interface LinkRowProps {
  link: InventoryLink;
  onPress: () => void;
}

/** Ports `.inv-link-row` (~line 3362) — the "Feedback & Referral Mechanism"
 * category's `kind: 'links'` rows. Always uses `INV_ICON.chat` regardless of
 * the specific link, matching the source exactly (`INV_ICON.chat` is
 * hardcoded in the row template, not looked up per-link). */
export function LinkRow({ link, onPress }: LinkRowProps) {
  const { colors, radii, spacing, shadows, font, fontSize } = useTheme();

  return (
    <Pressable
      onPress={onPress}
      style={[styles.row, shadows.card, { backgroundColor: colors.surface, borderRadius: radii.md, padding: spacing.lg }]}
    >
      <View style={[styles.icon, { backgroundColor: `${colors.blueLight}1F` }]}>
        <ChatIcon color={colors.blueLight} size={17} />
      </View>
      <View style={styles.textCol}>
        <Text style={{ fontFamily: font.interBold, fontSize: fontSize.md, color: colors.textPrimary }}>{link.label}</Text>
        <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.sm, color: colors.textSecondary, marginTop: 1 }}>
          {link.sub}
        </Text>
      </View>
      <ChevronRightIcon color={colors.textTertiary} size={15} />
    </Pressable>
  );
}

const styles = StyleSheet.create({
  row: { flexDirection: 'row', alignItems: 'center', gap: 12 },
  icon: { width: 36, height: 36, borderRadius: 10, alignItems: 'center', justifyContent: 'center', flexShrink: 0 },
  textCol: { flex: 1, minWidth: 0 },
});
