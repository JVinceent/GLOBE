import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { useNavigation, useRoute } from '@react-navigation/native';
import type { NativeStackNavigationProp } from '@react-navigation/native-stack';
import type { RouteProp } from '@react-navigation/native';
import { useTheme } from '../theme';
import { Screen } from '../components/Screen';
import { BackButton } from '../components/BackButton';
import { showToast } from '../state/toastStore';
import { inventoryCategories } from '../data/fixtures/inventory';
import { InvHeartIcon } from './inventory/icons';
import { ItemCard } from './inventory/ItemCard';
import { SummaryCard } from './inventory/SummaryCard';
import { LinkRow } from './inventory/LinkRow';
import { ProtoNote } from './inventory/ProtoNote';
import type { RootStackParamList } from '../navigation/types';
import type { InventoryItem } from '../data/types';

type CategoryDetailNavigationProp = NativeStackNavigationProp<RootStackParamList>;
type CategoryDetailRouteProp = RouteProp<RootStackParamList, 'CategoryDetail'>;

/**
 * Phase 10 — Inventory Category Detail.
 *
 * Ports INDEX.HTML's `openCategoryDetail()` (~line 3341): the category
 * blurb, an optional "community-donated" tag, and a body that renders
 * differently per `kind` — matching the source's own branching exactly
 * (`items` -> item list, `application` -> a single summary CTA card,
 * `slots` -> the same summary card plus optional "Materials on hand" and
 * "Choose a subject" sections, `links` -> a plain action-row list) — ending
 * in the same prototype disclaimer every inventory screen shows.
 *
 * Reachable for ANY category by id, including the 4 the Inventory root list
 * (Phase 9) special-cases straight to their own service screens
 * (`hygiene-granting`/`reviewer`/`contest`/`drrm`) — the source's own
 * `openCategoryDetail()` doesn't special-case those ids either; the
 * special-casing lives entirely in the list row's click handler, one level
 * up, so this screen stays a generic, id-driven renderer exactly like the
 * source's function is.
 */
export function CategoryDetailScreen() {
  const { colors, spacing, font, fontSize } = useTheme();
  const navigation = useNavigation<CategoryDetailNavigationProp>();
  const { categoryId } = useRoute<CategoryDetailRouteProp>().params;
  const category = inventoryCategories.find((c) => c.id === categoryId);

  if (!category) return null;

  const openItem = (item: InventoryItem) => navigation.navigate('ItemDetail', { categoryId: category.id, itemName: item.name });

  // Mirrors `Object.assign({name:summary.title,sub:summary.sub}, summary)`
  // (~line 3374/3380) — see ItemDetail.tsx's matching lookup fallback.
  const openSummary = () => {
    if (!category.summary) return;
    navigation.navigate('ItemDetail', { categoryId: category.id, itemName: category.summary.title });
  };

  return (
    <Screen scroll edges={['top']} contentStyle={{ paddingBottom: 26 }}>
      <View style={[styles.header, { paddingHorizontal: spacing.xxl, paddingTop: spacing.md, paddingBottom: spacing.lg }]}>
        <BackButton onPress={() => navigation.goBack()} accessibilityLabel="Back to Inventory" />
        <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.xl, color: colors.textPrimary }}>
          {category.name}
        </Text>
      </View>

      <View style={{ paddingHorizontal: spacing.xxl, gap: 16 }}>
        <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.base, color: colors.textSecondary, lineHeight: fontSize.base * 1.55 }}>
          {category.blurb}
        </Text>

        {category.donated ? (
          <View style={styles.donatedTag}>
            <InvHeartIcon color={colors.textTertiary} size={13} />
            <Text style={{ fontFamily: font.interSemiBold, fontSize: fontSize.sm, color: colors.textTertiary }}>
              Community-donated resources
            </Text>
          </View>
        ) : null}

        {category.kind === 'items' && category.items ? (
          <View style={{ gap: 10 }}>
            {category.items.map((item) => (
              <ItemCard key={item.name} item={item} onPress={() => openItem(item)} />
            ))}
          </View>
        ) : null}

        {category.kind === 'application' && category.summary ? (
          <SummaryCard summary={category.summary} onPress={openSummary} />
        ) : null}

        {category.kind === 'slots' ? (
          <>
            {category.summary ? <SummaryCard summary={category.summary} onPress={openSummary} /> : null}
            {category.materials ? (
              <View style={{ gap: 10 }}>
                <Text
                  style={{
                    fontFamily: font.interBold,
                    fontSize: fontSize.sm,
                    color: colors.textTertiary,
                    textTransform: 'uppercase',
                    letterSpacing: 1,
                  }}
                >
                  Materials on hand
                </Text>
                {category.materials.map((item) => (
                  <ItemCard key={item.name} item={item} onPress={() => openItem(item)} />
                ))}
              </View>
            ) : null}
            {category.slots ? (
              <View style={{ gap: 10 }}>
                <Text
                  style={{
                    fontFamily: font.interBold,
                    fontSize: fontSize.sm,
                    color: colors.textTertiary,
                    textTransform: 'uppercase',
                    letterSpacing: 1,
                  }}
                >
                  Choose a subject
                </Text>
                {category.slots.map((item) => (
                  <ItemCard key={item.name} item={item} onPress={() => openItem(item)} />
                ))}
              </View>
            ) : null}
          </>
        ) : null}

        {category.kind === 'links' && category.links ? (
          <View style={{ gap: 10 }}>
            {category.links.map((link) => (
              <LinkRow
                key={link.label}
                link={link}
                onPress={() => {
                  if (link.action === 'submit') {
                    navigation.navigate('Feedback');
                  } else {
                    showToast(`${link.label} — this screen isn’t built yet.`);
                  }
                }}
              />
            ))}
          </View>
        ) : null}

        <ProtoNote />
      </View>
    </Screen>
  );
}

const styles = StyleSheet.create({
  header: { flexDirection: 'row', alignItems: 'center', gap: 12 },
  donatedTag: { flexDirection: 'row', alignItems: 'center', gap: 5, alignSelf: 'flex-start' },
});
