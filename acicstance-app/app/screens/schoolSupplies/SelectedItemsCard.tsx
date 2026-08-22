import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { useTheme } from '../../theme';
import { Card } from '../../components/Card';
import { Button } from '../../components/Button';
import { Stepper } from '../../components/Stepper';
import type { SchoolSupplyItem, SchoolSuppliesMode } from '../../data/types';

interface SelectedItemsCardProps {
  mode: SchoolSuppliesMode;
  items: SchoolSupplyItem[];
  addedNames: string[];
  qty: Record<string, number>;
  onChangeQty: (name: string, delta: number) => void;
  onRemove: (name: string) => void;
  onAddAnother: () => void;
  onContinue: () => void;
}

/**
 * Ports `renderSSCart()` (~line 2450) — the persistent "Selected Items"
 * section below the item list. Empty state (`.ss-empty-note`) when nothing's
 * been added yet; otherwise the review card (`.ss-cart-card`) with a
 * per-item quantity stepper, Remove, "+ Add another item", and the
 * mode-specific Continue button. Always visible (never conditionally
 * unmounted from the layout) — matching the source's own "persistent" comment
 * (~line 1449) so the user always sees what's picked and what's next.
 */
export function SelectedItemsCard({ mode, items, addedNames, qty, onChangeQty, onRemove, onAddAnother, onContinue }: SelectedItemsCardProps) {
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

  const continueLabel = mode === 'granting' ? 'Continue to Request →' : 'Continue to Borrow →';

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
              <Stepper
                value={q}
                onChange={(n) => onChangeQty(name, n > q ? 1 : -1)}
                min={1}
                max={item?.avail ?? q}
              />
              <Pressable onPress={() => onRemove(name)}>
                <Text style={{ fontFamily: font.interSemiBold, fontSize: 10, color: colors.textTertiary }}>Remove</Text>
              </Pressable>
            </View>
          </View>
        );
      })}

      <Pressable
        onPress={onAddAnother}
        style={[styles.addAnother, { borderColor: colors.border, borderRadius: 8 }]}
      >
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
