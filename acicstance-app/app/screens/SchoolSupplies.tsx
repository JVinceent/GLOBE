import React, { useRef, useState } from 'react';
import { LayoutChangeEvent, ScrollView, StyleSheet, Text, View } from 'react-native';
import { useNavigation } from '@react-navigation/native';
import type { NativeStackNavigationProp } from '@react-navigation/native-stack';
import { useTheme } from '../theme';
import { Screen } from '../components/Screen';
import { BackButton } from '../components/BackButton';
import { Card } from '../components/Card';
import { showToast } from '../state/toastStore';
import { ssGrantingItems, ssBorrowingItems } from '../data/fixtures/schoolSupplies';
import { ssIcon, BorrowBoxIcon } from './schoolSupplies/icons';
import { ModeCard } from './schoolSupplies/ModeCard';
import { SupplyItemRow } from './schoolSupplies/SupplyItemRow';
import { SelectedItemsCard } from './schoolSupplies/SelectedItemsCard';
import type { RootStackParamList } from '../navigation/types';
import type { SchoolSuppliesMode } from '../data/types';

/** Per-mode pending quantity + committed cart, kept entirely separate so
 * switching modes never touches the other mode's in-progress state — ports
 * `ssQty = {granting:{}, borrowing:{}}` / `ssAdded = {granting:{}, borrowing:{}}`
 * (~line 2373). */
interface ModeState {
  qty: Record<string, number>;
  added: Record<string, boolean>;
}

const EMPTY_MODE_STATE: ModeState = { qty: {}, added: {} };

/**
 * Phase 12 — School Supplies.
 *
 * Ports INDEX.HTML's `#schoolSuppliesView` (~line 1419) end to end: the
 * Granting/Borrowing mode toggle, the per-mode browsable item list with its
 * quantity stepper and Add Item button, and the persistent Selected Items
 * cart with per-item quantity editing, Remove, "+ Add another item", and
 * Continue. `ssGetQty`/`ssChangeBrowseQty`/`ssAddItem`/`ssChangeCartQty`/
 * `ssRemoveItem` (~line 2379-2406) are reproduced as plain state updates
 * instead of DOM re-renders, but the same rules apply throughout: quantity
 * is chosen before adding, capped at `avail`, frozen once out of stock or
 * already added, and Continue clears only the CURRENT mode's cart (~line
 * 2495-2496) while leaving the other mode's untouched. Reached from Home's
 * carousel or the Services Directory (Phase 8, `openService()` routes both
 * to the same `SchoolSupplies` screen); its back button always returns Home,
 * matching the source's `closeSchoolSupplies()` (~line 2525), which is not
 * conditional on entry point the way Hygiene/Reviewer Hub's `fromHome` is.
 */
export function SchoolSuppliesScreen() {
  const { colors, spacing, font, fontSize } = useTheme();
  const navigation = useNavigation<NativeStackNavigationProp<RootStackParamList>>();
  const scrollRef = useRef<ScrollView>(null);
  const listY = useRef(0);

  const [mode, setMode] = useState<SchoolSuppliesMode>('granting');
  const [byMode, setByMode] = useState<Record<SchoolSuppliesMode, ModeState>>({
    granting: EMPTY_MODE_STATE,
    borrowing: EMPTY_MODE_STATE,
  });

  const items = mode === 'granting' ? ssGrantingItems : ssBorrowingItems;
  const current = byMode[mode];
  const listLabel = mode === 'granting' ? 'School Supplies' : 'School Essentials';

  // Lazily defaults an item's pending quantity to 1 (0 if out of stock) the
  // first time it's browsed — ports `ssGetQty()` (~line 2379) as a pure read
  // instead of a memoizing side effect.
  const getQty = (name: string, avail: number) => current.qty[name] ?? (avail > 0 ? 1 : 0);

  const patchMode = (patch: Partial<ModeState>) =>
    setByMode((prev) => ({ ...prev, [mode]: { ...prev[mode], ...patch } }));

  const changeBrowseQty = (name: string, avail: number, delta: number) => {
    const next = Math.max(1, Math.min(avail, getQty(name, avail) + delta));
    patchMode({ qty: { ...current.qty, [name]: next } });
  };

  const addItem = (name: string) => {
    patchMode({ added: { ...current.added, [name]: true } });
  };

  const changeCartQty = (name: string, avail: number, delta: number) => {
    const cur = current.qty[name] ?? 1;
    const next = Math.max(1, Math.min(avail, cur + delta));
    patchMode({ qty: { ...current.qty, [name]: next } });
  };

  const removeItem = (name: string) => {
    const qty = { ...current.qty };
    const added = { ...current.added };
    delete qty[name];
    delete added[name];
    patchMode({ qty, added });
  };

  const addedNames = Object.keys(current.added);

  const handleContinue = () => {
    const msg =
      mode === 'granting'
        ? `Request sent for ${addedNames.length} item type${addedNames.length === 1 ? '' : 's'} — pick up at the CICS help desk.`
        : `Borrow request sent for ${addedNames.length} item type${addedNames.length === 1 ? '' : 's'} — you’ll be notified once it’s ready.`;
    showToast(msg, 'success');
    patchMode(EMPTY_MODE_STATE);
  };

  const onListLayout = (e: LayoutChangeEvent) => {
    listY.current = e.nativeEvent.layout.y;
  };
  const scrollToList = () => {
    scrollRef.current?.scrollTo({ y: Math.max(0, listY.current - 12), animated: true });
  };

  return (
    <Screen scroll edges={['top']} contentStyle={{ paddingBottom: 26 }} scrollRef={scrollRef}>
      <View style={[styles.header, { paddingHorizontal: spacing.xxl, paddingTop: spacing.md, paddingBottom: spacing.lg }]}>
        <BackButton onPress={() => navigation.goBack()} accessibilityLabel="Back to Home" />
        <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.xl, color: colors.textPrimary }}>
          School Supplies
        </Text>
      </View>

      <View style={{ paddingHorizontal: spacing.xxl, gap: 16 }}>
        <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.base, color: colors.textSecondary, lineHeight: fontSize.base * 1.55 }}>
          Get essential school supplies or borrow useful academic equipment.
        </Text>

        <View style={{ gap: 10, marginBottom: 4 }}>
          <ModeCard
            icon={ssIcon('pen', colors.blueLight, 24)}
            name="School Supplies Granting"
            desc="Receive basic school supplies for your academic needs."
            selected={mode === 'granting'}
            onPress={() => setMode('granting')}
          />
          <ModeCard
            icon={<BorrowBoxIcon color={colors.blueLight} size={24} />}
            name="School Essentials Borrowing"
            desc="Borrow useful academic essentials and return them after use."
            selected={mode === 'borrowing'}
            onPress={() => setMode('borrowing')}
          />
        </View>

        <View style={{ gap: 8 }} onLayout={onListLayout}>
          <Text style={{ fontFamily: font.interBold, fontSize: 10.5, color: colors.textTertiary, textTransform: 'uppercase', letterSpacing: 1 }}>
            {listLabel}
          </Text>

          <Card radius="md" style={{ padding: 0, overflow: 'hidden' }}>
            {items.map((item, i) => (
              <SupplyItemRow
                key={item.name}
                item={item}
                qty={getQty(item.name, item.avail)}
                added={!!current.added[item.name]}
                onChangeQty={(delta) => changeBrowseQty(item.name, item.avail, delta)}
                onAdd={() => addItem(item.name)}
                isLast={i === items.length - 1}
              />
            ))}
          </Card>
        </View>

        <SelectedItemsCard
          mode={mode}
          items={items}
          addedNames={addedNames}
          qty={current.qty}
          onChangeQty={(name, delta) => changeCartQty(name, items.find((it) => it.name === name)!.avail, delta)}
          onRemove={removeItem}
          onAddAnother={scrollToList}
          onContinue={handleContinue}
        />
      </View>
    </Screen>
  );
}

const styles = StyleSheet.create({
  header: { flexDirection: 'row', alignItems: 'center', gap: 12 },
});
