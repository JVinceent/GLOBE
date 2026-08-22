import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { useTheme } from '../../theme';
import { Stepper } from '../../components/Stepper';
import { resourceIcon } from './icons';
import { SS_LOW_STOCK } from '../../data/fixtures/schoolSupplies';
import type { ResourceItem } from '../../data/types';

interface ResourceItemRowProps {
  item: ResourceItem;
  qty: number;
  added: boolean;
  onChangeQty: (delta: number) => void;
  onAdd: () => void;
  isLast?: boolean;
}

/**
 * Ports `.ss-item-row` (~line 804, template shared verbatim by
 * `renderHgList()`/`renderRhList()`, ~line 2574/2735) — the same row shape
 * School Supplies' `SupplyItemRow` (Phase 12) uses, generalized here since
 * this phase builds the shared system Hygiene AND Reviewer Hub both consume
 * (Migration.md's "why combined" for Phase 13). The only real difference
 * from Phase 12's version: the CTA verb and added-label are per-item
 * (`item.action`/`item.addedLabel`, Reviewer Hub's 'Borrow'/'Receive'),
 * defaulting to 'Add Item'/'✓ Added' when a fixture doesn't set them
 * (School Supplies/Hygiene style — ported from the source's own `it.action
 * ?? 'Add Item'`-shaped ternaries at ~line 2748-2749 vs ~line 2587-2588).
 * Stepper locking mirrors Phase 12's `SupplyItemRow` exactly: pinning
 * `min`/`max` to the current quantity when out of stock or already added
 * lets `Stepper`'s own bounds-disabling do the rest.
 */
export function ResourceItemRow({ item, qty, added, onChangeQty, onAdd, isLast }: ResourceItemRowProps) {
  const { colors, font, fontSize } = useTheme();
  const outOfStock = item.avail === 0;
  const locked = outOfStock || added;
  const action = item.action ?? 'Add Item';
  const addedLabel = item.addedLabel ?? '✓ Added';

  const statusColor = outOfStock ? colors.error : item.avail <= SS_LOW_STOCK ? colors.warning : colors.success;
  const statusLabel = outOfStock ? 'Out of stock' : item.avail <= SS_LOW_STOCK ? `${item.avail} available · Low stock` : `${item.avail} available`;

  return (
    <View style={[styles.row, { paddingVertical: 12, paddingHorizontal: 16 }, !isLast && { borderBottomWidth: 1, borderBottomColor: colors.border }]}>
      <View style={styles.top}>
        <View style={styles.icon}>{resourceIcon(item.icon, colors.blueLight, 22)}</View>
        <View style={styles.info}>
          <Text style={{ fontFamily: font.interBold, fontSize: fontSize.md, color: colors.textPrimary }}>{item.name}</Text>
          <Text style={{ fontFamily: font.interSemiBold, fontSize: fontSize.sm, color: statusColor }}>{statusLabel}</Text>
        </View>
      </View>

      <View style={styles.actions}>
        <Stepper value={qty} onChange={(n) => onChangeQty(n > qty ? 1 : -1)} min={locked ? qty : 1} max={locked ? qty : item.avail} />
        {outOfStock ? (
          <View style={[styles.addBtn, { borderColor: colors.textTertiary }]}>
            <Text style={{ fontFamily: font.interBold, fontSize: fontSize.sm, color: colors.textTertiary }}>Unavailable</Text>
          </View>
        ) : added ? (
          <View style={[styles.addBtn, { borderColor: colors.success, backgroundColor: `${colors.success}1A` }]}>
            <Text style={{ fontFamily: font.interBold, fontSize: fontSize.sm, color: colors.success }}>{addedLabel}</Text>
          </View>
        ) : (
          <Pressable onPress={onAdd} style={[styles.addBtn, { borderColor: colors.blueLight }]}>
            <Text style={{ fontFamily: font.interBold, fontSize: fontSize.sm, color: colors.blueLight }}>{action}</Text>
          </Pressable>
        )}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  row: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', gap: 14 },
  top: { flexDirection: 'row', alignItems: 'flex-start', gap: 10, flex: 1, minWidth: 0 },
  icon: { width: 22, height: 22, alignItems: 'center', justifyContent: 'center', flexShrink: 0 },
  info: { flex: 1, minWidth: 0, gap: 3 },
  actions: { alignItems: 'flex-end', gap: 8, flexShrink: 0 },
  addBtn: { borderWidth: 1.5, borderRadius: 999, paddingVertical: 10, paddingHorizontal: 14, alignItems: 'center', justifyContent: 'center' },
});
