import React, { useRef } from 'react';
import { LayoutChangeEvent, ScrollView, StyleSheet, Text, View } from 'react-native';
import { useNavigation, useRoute } from '@react-navigation/native';
import type { NativeStackNavigationProp } from '@react-navigation/native-stack';
import type { RouteProp } from '@react-navigation/native';
import { useTheme } from '../theme';
import { Screen } from '../components/Screen';
import { BackButton } from '../components/BackButton';
import { Card } from '../components/Card';
import { showToast } from '../state/toastStore';
import { hgItems } from '../data/fixtures/hygiene';
import { ResourceItemRow } from './resourceRequest/ResourceItemRow';
import { ResourceCart } from './resourceRequest/ResourceCart';
import { useResourceRequestList } from './resourceRequest/useResourceRequestList';
import type { RootStackParamList } from '../navigation/types';

type HygieneRouteProp = RouteProp<RootStackParamList, 'Hygiene'>;

/**
 * Phase 13 — Hygiene Essentials Granting.
 *
 * Ports INDEX.HTML's `#hygieneGrantingView` (~line 1457): the same compact
 * granting layout/behavior as School Supplies (Add Item -> ✓ Added -> cart
 * -> Continue to Request), just a single list — no Granting/Borrowing tabs
 * needed here (`renderHgList()`/`renderHgCart()`, ~line 2573-2658, ported
 * via the shared `useResourceRequestList`/`ResourceItemRow`/`ResourceCart`
 * this phase builds for both Hygiene and Reviewer Hub).
 *
 * Reachable two ways — Home's Services carousel ("Hygiene Kits") and
 * Inventory ("Hygiene Essentials Granting") — so the back button has to
 * remember which one to return to (`hgReturnTo`, ~line 2665). The source's
 * `showShellView('homeView','navHome')` unconditionally lands on Home when
 * `fromHome`, regardless of how many screens are actually on top of it (e.g.
 * reached via the Services Directory, which the source has already closed
 * by the time Hygiene opens) — `popToTop()` reproduces that "always land on
 * Home" semantics exactly, rather than a plain `goBack()` which would only
 * pop one level and could land on the Directory instead. When NOT
 * `fromHome`, Inventory is guaranteed to be the immediate stack parent
 * (it's the only entry point that ever passes `fromHome: false`, see
 * `Inventory.tsx`'s `openCategory`), so a plain `goBack()` is correct there.
 * The back button's aria-label is "Back to Inventory" in the source
 * literally, regardless of `fromHome` — preserved as static text rather
 * than switched to "Back to Home" when `fromHome` is true, matching the
 * source exactly (it never updates this label dynamically either).
 */
export function HygieneScreen() {
  const { colors, spacing, font, fontSize } = useTheme();
  const navigation = useNavigation<NativeStackNavigationProp<RootStackParamList>>();
  const { fromHome } = useRoute<HygieneRouteProp>().params;
  const scrollRef = useRef<ScrollView>(null);
  const listY = useRef(0);

  const { qty, added, addedNames, getQty, changeBrowseQty, addItem, changeCartQty, removeItem, reset } = useResourceRequestList();

  const handleBack = () => {
    if (fromHome) navigation.popToTop();
    else navigation.goBack();
  };

  const handleContinue = () => {
    showToast(`Request sent for ${addedNames.length} item type${addedNames.length === 1 ? '' : 's'} — pick up at the CICS help desk.`, 'success');
    reset();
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
        <BackButton onPress={handleBack} accessibilityLabel="Back to Inventory" />
        <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.xl, color: colors.textPrimary }}>
          Hygiene Essentials Granting
        </Text>
      </View>

      <View style={{ paddingHorizontal: spacing.xxl, gap: 16 }}>
        <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.base, color: colors.textSecondary, lineHeight: fontSize.base * 1.55 }}>
          Hygiene kit distribution
        </Text>

        <View style={{ gap: 8 }} onLayout={onListLayout}>
          <Text style={{ fontFamily: font.interBold, fontSize: 10.5, color: colors.textTertiary, textTransform: 'uppercase', letterSpacing: 1 }}>
            Hygiene Essentials
          </Text>

          <Card radius="md" style={{ padding: 0, overflow: 'hidden' }}>
            {hgItems.map((item, i) => (
              <ResourceItemRow
                key={item.name}
                item={item}
                qty={getQty(item.name, item.avail)}
                added={!!added[item.name]}
                onChangeQty={(delta) => changeBrowseQty(item.name, item.avail, delta)}
                onAdd={() => addItem(item.name)}
                isLast={i === hgItems.length - 1}
              />
            ))}
          </Card>
        </View>

        <ResourceCart
          items={hgItems}
          addedNames={addedNames}
          qty={qty}
          continueLabel="Continue to Request →"
          onChangeQty={(name, delta) => changeCartQty(name, hgItems.find((it) => it.name === name)!.avail, delta)}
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
