import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { useTheme } from '../../theme';
import { Card } from '../../components/Card';
import { Button } from '../../components/Button';
import { Stepper } from '../../components/Stepper';
import type { ResourceItem } from '../../data/types';

interface ResourceCartProps {
  items: ResourceItem[];
  addedNames: string[];
  qty: Record<string, number>;
  continueLabel: string;
  onChangeQty: (name: string, delta: number) => void;
  onRemove: (name: string) => void;
  onAddAnother: () => void;
  onContinue: () => void;
}

/**
 * Ports `renderHgCart()`/`renderRhCart()` (~line 2613/2774) — the same
 * persistent "Selected Items" section School Supplies' `SelectedItemsCard`
 * (Phase 12) uses, generalized here since this phase builds the shared
 * system Hygiene and Reviewer Hub both consume. Unlike Phase 12's version,
 * there's no mode to derive the Continue label from (neither screen has
 * Granting/Borrowing tabs) — the caller passes the exact fixed label each
 * screen's own `renderXCart()` hardcodes ('Continue to Request →' for
 * Hygiene, 'Continue to Borrow →' for Reviewer Hub).
 */
export function ResourceCart({ items, addedNames, qty, continueLabel, onChangeQty, onRemove, onAddAnother, onContinue }: ResourceCartProps) {
  const { colors, radii, font, fontSize } = useTheme();

  if (addedNames.length === 0) {
    return (
      <View style={[styles.empty, { borderColor: colors.border, borderRadius: radii.md }]}>
        <Text style={{ fontFamily: font.poppinsBold, fontSize: fontSize.md, color: colors.textSecondary, marginBottom: 4, textAlign: 'center' }}>
          No items selected yet
        </Text>
        <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.sm, color: colors.textTertiary, textAlign: 'center' }}>
          Add items from the list above to create your request.
        </Text>
      </View>
    );
  }

  return (
    <Card radius="md">
      <View style={styles.head}>
        <Text style={{ fontFamily: font.interBold, fontSize: fontSize.base, color: colors.textTertiary, textTransform: 'uppercase', letterSpacing: 1 }}>
          Selected Items
        </Text>
        <View style={[styles.count, { backgroundColor: colors.blueLight }]}>
          <Text style={{ fontFamily: font.poppinsBold, fontSize: 10, color: '#04101f' }}>{addedNames.length}</Text>
        </View>
      </View>

      {addedNames.map((name, i) => {
        const item = items.find((it) => it.name === name);
        const q = qty[name] ?? 1;
        return (
          <View
            key={name}
            style={[styles.row, { paddingVertical: 10 }, i < addedNames.length - 1 && { borderBottomWidth: 1, borderBottomColor: colors.border }]}
          >
            <Text style={{ fontFamily: font.interBold, fontSize: fontSize.sm, color: colors.textPrimary, flex: 1, minWidth: 0 }}>{name}</Text>
            <View style={styles.controls}>
              <Stepper value={q} onChange={(n) => onChangeQty(name, n > q ? 1 : -1)} min={1} max={item?.avail ?? q} />
              <Pressable onPress={() => onRemove(name)}>
                <Text style={{ fontFamily: font.interSemiBold, fontSize: 10, color: colors.textTertiary }}>Remove</Text>
              </Pressable>
            </View>
          </View>
        );
      })}

      <Pressable onPress={onAddAnother} style={[styles.addAnother, { borderColor: colors.border, borderRadius: 8 }]}>
        <Text style={{ fontFamily: font.interBold, fontSize: fontSize.sm, color: colors.blueLight, textAlign: 'center' }}>
          + Add another item
        </Text>
      </Pressable>

      <View style={[styles.divider, { backgroundColor: colors.border }]} />

      <Button label={continueLabel} onPress={onContinue} />
    </Card>
  );
}

const styles = StyleSheet.create({
  empty: { alignItems: 'center', padding: 20, borderWidth: 1.5, borderStyle: 'dashed' },
  head: { flexDirection: 'row', alignItems: 'center', gap: 8, marginBottom: 6 },
  count: { minWidth: 20, height: 20, borderRadius: 999, alignItems: 'center', justifyContent: 'center', paddingHorizontal: 6 },
  row: { flexDirection: 'row', alignItems: 'center', gap: 10 },
  controls: { flexDirection: 'row', alignItems: 'center', gap: 10, flexShrink: 0 },
  addAnother: { borderWidth: 1.5, borderStyle: 'dashed', padding: 10, marginTop: 12 },
  divider: { height: 1, marginVertical: 14 },
});
