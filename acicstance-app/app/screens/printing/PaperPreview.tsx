import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { useTheme } from '../../theme';

interface PaperPreviewProps {
  label: string;
}

/** Ports `.print-paper-preview` (~line 758) — the small dog-eared card
 * showing the selected paper size, sat beside the paper-type tile grid
 * (`.print-paper-layout`, row height determined by its taller sibling — the
 * tile grid — via flex `align-items:stretch`, same as here). The source
 * renders the size label with `writing-mode:vertical-rl` +
 * `rotate(180deg)`; RN has no vertical writing mode, so this rotates a
 * normal horizontal `Text` -90° instead, the standard RN equivalent. */
export function PaperPreview({ label }: PaperPreviewProps) {
  const { colors, shadows, font } = useTheme();

  return (
    <View style={[styles.box, shadows.card, { width: 64, backgroundColor: colors.surface }]}>
      <View style={[styles.dogEar, { borderTopColor: colors.surface3 }]} />
      <View style={styles.labelWrap}>
        <Text style={[styles.label, { fontFamily: font.interBold, color: colors.textTertiary }]}>{label}</Text>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  box: { borderRadius: 6, position: 'relative', overflow: 'hidden' },
  dogEar: {
    position: 'absolute',
    top: 0,
    right: 0,
    width: 0,
    height: 0,
    borderTopWidth: 14,
    borderLeftWidth: 14,
    borderLeftColor: 'transparent',
  },
  labelWrap: { position: 'absolute', left: 0, right: 0, bottom: 8, alignItems: 'center' },
  label: { fontSize: 9.5, transform: [{ rotate: '-90deg' }] },
});
