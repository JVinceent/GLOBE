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
import { rhItems } from '../data/fixtures/reviewerHub';
import { ResourceItemRow } from './resourceRequest/ResourceItemRow';
import { ResourceCart } from './resourceRequest/ResourceCart';
import { useResourceRequestList } from './resourceRequest/useResourceRequestList';
import type { RootStackParamList } from '../navigation/types';

type ReviewerHubRouteProp = RouteProp<RootStackParamList, 'ReviewerHub'>;

/**
 * Phase 13 — Reviewer Hub.
 *
 * Ports INDEX.HTML's `#reviewerHubView` (~line 1476): the same compact
 * resource-borrowing layout as School Supplies/Hygiene, but each resource
 * carries its own action verb — 'Borrow' for physical materials, 'Receive'
 * for the one digital item (Recorded Lecture Access Codes / Links) — since
 * this isn't purely a granting flow (`renderRhList()`/`renderRhCart()`,
 * ~line 2734-2819, ported via the same shared `useResourceRequestList`/
 * `ResourceItemRow`/`ResourceCart` Hygiene uses). Continue's toast wording
 * also differs from Hygiene/School Supplies: "resource type(s)" and "the
 * CICS help desk will process this shortly" rather than "item type(s)" /
 * "pick up at the CICS help desk" (~line 2814) — preserved verbatim, not
 * unified, since the source itself keeps them distinct.
 *
 * Reachable two ways — Home's Services carousel ("Reviewer Hub") and
 * Inventory — same two-entry-point back-navigation pattern as Hygiene
 * (`rhReturnTo`, ~line 2826): `popToTop()` when `fromHome` (always lands on
 * Home, matching `showShellView('homeView','navHome')`'s unconditional
 * behavior regardless of stack depth), plain `goBack()` otherwise (Inventory
 * is guaranteed the immediate parent whenever `fromHome` is false). The back
 * button's aria-label is the source's plain, static "Back" (~line 1478,
 * `BackButton`'s own default) — no destination noun, unlike Hygiene's
 * "Back to Inventory" — preserved exactly, not synthesized.
 */
export function ReviewerHubScreen() {
  const { colors, spacing, font, fontSize } = useTheme();
  const navigation = useNavigation<NativeStackNavigationProp<RootStackParamList>>();
  const { fromHome } = useRoute<ReviewerHubRouteProp>().params;
  const scrollRef = useRef<ScrollView>(null);
  const listY = useRef(0);

  const { qty, added, addedNames, getQty, changeBrowseQty, addItem, changeCartQty, removeItem, reset } = useResourceRequestList();

  const handleBack = () => {
    if (fromHome) navigation.popToTop();
    else navigation.goBack();
  };

  const handleContinue = () => {
    showToast(
      `Request sent for ${addedNames.length} resource type${addedNames.length === 1 ? '' : 's'} — the CICS help desk will process this shortly.`,
      'success'
    );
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
        <BackButton onPress={handleBack} />
        <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.xl, color: colors.textPrimary }}>
          Reviewer Hub
        </Text>
      </View>

      <View style={{ paddingHorizontal: spacing.xxl, gap: 16 }}>
        <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.base, color: colors.textSecondary, lineHeight: fontSize.base * 1.55 }}>
          Academic reviewers and study materials
        </Text>

        <View style={{ gap: 8 }} onLayout={onListLayout}>
          <Text style={{ fontFamily: font.interBold, fontSize: 10.5, color: colors.textTertiary, textTransform: 'uppercase', letterSpacing: 1 }}>
            Reviewer Hub
          </Text>

          <Card radius="md" style={{ padding: 0, overflow: 'hidden' }}>
            {rhItems.map((item, i) => (
              <ResourceItemRow
                key={item.name}
                item={item}
                qty={getQty(item.name, item.avail)}
                added={!!added[item.name]}
                onChangeQty={(delta) => changeBrowseQty(item.name, item.avail, delta)}
                onAdd={() => addItem(item.name)}
                isLast={i === rhItems.length - 1}
              />
            ))}
          </Card>
        </View>

        <ResourceCart
          items={rhItems}
          addedNames={addedNames}
          qty={qty}
          continueLabel="Continue to Borrow →"
          onChangeQty={(name, delta) => changeCartQty(name, rhItems.find((it) => it.name === name)!.avail, delta)}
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
