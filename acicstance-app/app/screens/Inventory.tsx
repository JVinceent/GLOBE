import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { useNavigation } from '@react-navigation/native';
import type { NativeStackNavigationProp } from '@react-navigation/native-stack';
import { useTheme } from '../theme';
import { Screen } from '../components/Screen';
import { BackButton } from '../components/BackButton';
import { StatusPill } from '../components/StatusPill';
import { ChevronRightIcon } from './home/icons';
import { invIcon, InfoIcon } from './inventory/icons';
import { inventoryCategories } from '../data/fixtures/inventory';
import type { RootStackParamList } from '../navigation/types';
import type { InventoryCategory } from '../data/types';

/**
 * Phase 9 — Inventory Root.
 *
 * Ports INDEX.HTML's `#inventoryView` (~line 1563): the intro copy, the
 * "availability changes" info banner, the full category list (every entry
 * in `inventoryCategories`, Phase 0's fixture — unchanged, nothing invented),
 * and the prototype disclaimer note. Reached from Home's Quick Access
 * "Inventory" tile (Phase 4).
 *
 * Every row renders identically regardless of `kind` ('items' | 'slots' |
 * 'application' | 'links') — the source's own `invCatList` template
 * (~line 3293) doesn't branch on `kind` either; that distinction only drives
 * which layout Category Detail renders per category (Phase 10). This phase
 * only needs each row's `status` (positive/attention/informational — see
 * below) to render correctly via the shared `StatusPill`.
 *
 * Four specific categories (`hygiene-granting`, `reviewer`, `contest`,
 * `drrm`) don't open a generic category detail at all — the source routes
 * them straight to their own existing service screens instead
 * (`openHygieneGranting(false)` etc., ~line 3301-3304), the same
 * destinations Home's carousel/Services Directory reach for those services,
 * but with `fromHome: false` this time (source passes a fixed `false` from
 * here vs a fixed `true` from Home/the directory — it's not a "which button
 * did you tap" flag, it's literally what each destination's own `fromHome`
 * param is called: whether ITS OWN back button should return to Home or to
 * Inventory, see e.g. `openHygieneGranting()`'s `hgReturnTo` at ~line 2667).
 * Every other category opens the (still Phase-10-placeholder) CategoryDetail
 * route with its `categoryId`.
 */
export function InventoryScreen() {
  const { colors, spacing, font, fontSize } = useTheme();
  const navigation = useNavigation<NativeStackNavigationProp<RootStackParamList>>();

  const openCategory = (cat: InventoryCategory) => {
    switch (cat.id) {
      case 'hygiene-granting':
        navigation.navigate('Hygiene', { fromHome: false });
        return;
      case 'reviewer':
        navigation.navigate('ReviewerHub', { fromHome: false });
        return;
      case 'contest':
        navigation.navigate('AcademicContest', { fromHome: false });
        return;
      case 'drrm':
        navigation.navigate('Drrm', { fromHome: false });
        return;
      default:
        navigation.navigate('CategoryDetail', { categoryId: cat.id });
    }
  };

  return (
    <Screen scroll edges={['top']} contentStyle={{ paddingBottom: 26 }}>
      <View style={[styles.header, { paddingHorizontal: spacing.xxl, paddingTop: spacing.md, paddingBottom: spacing.lg }]}>
        <BackButton onPress={() => navigation.goBack()} accessibilityLabel="Back to Home" />
        <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.xl, color: colors.textPrimary }}>
          Inventory
        </Text>
      </View>

      <View style={{ paddingHorizontal: spacing.xxl, gap: 16 }}>
        <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.base, color: colors.textSecondary, lineHeight: fontSize.base * 1.55 }}>
          Check available resources, services, and slots before requesting.
        </Text>

        <View
          style={[
            styles.infoBanner,
            {
              borderRadius: 8,
              padding: 12,
              backgroundColor: `${colors.blueLight}1A`,
              borderColor: `${colors.blueLight}38`,
            },
          ]}
        >
          <InfoIcon color={colors.blueLight} />
          <Text style={{ fontFamily: font.interSemiBold, fontSize: fontSize.base, color: colors.blueLight, lineHeight: fontSize.base * 1.4, flex: 1 }}>
            Availability changes as students borrow, request, and return resources. If an item is currently
            unavailable, check back later for the next available stock.
          </Text>
        </View>

        <View style={{ gap: 10 }}>
          {inventoryCategories.map((cat, i) => (
            <CategoryRow key={cat.id} category={cat} gradIndex={i} onPress={() => openCategory(cat)} />
          ))}
        </View>

        <Text
          style={{
            fontFamily: font.interRegular,
            fontStyle: 'italic',
            fontSize: fontSize.sm,
            color: colors.textTertiary,
            textAlign: 'center',
            marginTop: 4,
          }}
        >
          Sample availability — updates in real time in the live system.
        </Text>
      </View>
    </Screen>
  );
}

function CategoryRow({ category, gradIndex, onPress }: { category: InventoryCategory; gradIndex: number; onPress: () => void }) {
  const { colors, radii, spacing, shadows, font, fontSize } = useTheme();

  // Ports `INV_GRAD` (~line 3152) — 4 brand-blue gradient pairs, cycled by
  // list position rather than tied to any particular category.
  const gradients: [string, string][] = [
    [colors.blueMid, colors.blueDeep],
    [colors.cyan, colors.blueMid],
    [colors.blueLight, colors.blueMid],
    [colors.blueDeep, colors.cyan],
  ];
  const [g1, g2] = gradients[gradIndex % gradients.length];

  return (
    <Pressable
      onPress={onPress}
      style={[
        styles.row,
        shadows.card,
        { backgroundColor: colors.surface, borderRadius: radii.md, paddingVertical: 12, paddingHorizontal: spacing.lg },
      ]}
    >
      <LinearGradient colors={[g1, g2]} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={styles.icon}>
        {invIcon(category.icon, 'white', 19)}
      </LinearGradient>
      <View style={styles.textCol}>
        <Text style={{ fontFamily: font.poppinsBold, fontSize: fontSize.md, color: colors.textPrimary }}>{category.name}</Text>
        <StatusPill {...category.status} />
      </View>
      <ChevronRightIcon color={colors.textTertiary} size={15} />
    </Pressable>
  );
}

const styles = StyleSheet.create({
  header: { flexDirection: 'row', alignItems: 'center', gap: 12 },
  infoBanner: { flexDirection: 'row', alignItems: 'flex-start', gap: 8, borderWidth: 1 },
  row: { flexDirection: 'row', alignItems: 'center', gap: 12 },
  icon: { width: 38, height: 38, borderRadius: 10, alignItems: 'center', justifyContent: 'center', flexShrink: 0 },
  textCol: { flex: 1, minWidth: 0, gap: 5 },
});
