import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { useNavigation, useRoute } from '@react-navigation/native';
import type { NativeStackNavigationProp } from '@react-navigation/native-stack';
import type { RouteProp } from '@react-navigation/native';
import { useTheme } from '../theme';
import { Screen } from '../components/Screen';
import { BackButton } from '../components/BackButton';
import { Card } from '../components/Card';
import { Button } from '../components/Button';
import { showToast } from '../state/toastStore';
import { acsItems } from '../data/fixtures/academicContest';
import { SupportRow } from './academicContest/SupportRow';
import { MegaphoneIcon } from './academicContest/icons';
import type { RootStackParamList } from '../navigation/types';

type AcademicContestRouteProp = RouteProp<RootStackParamList, 'AcademicContest'>;

/**
 * Phase 14 — Academic Contest Support.
 *
 * Ports INDEX.HTML's `#academicContestView` (~line 1495): deliberately
 * simple — a static list of what's available (`acsItems`, no quantities, no
 * cart, no tracking, per the source's own "explicitly out of scope for this
 * first pass" comment, ~line 2855), a promo callout, and ONE request action
 * (`acsRequestBtn`, ~line 2870-2872) that always fires the same success
 * toast — not a per-item action, and not stateful (no "added"/quantity
 * concept anywhere on this screen, unlike Phase 12/13's item-selection
 * flows). Migration.md is explicit: do not accidentally turn this into
 * another inventory workflow.
 *
 * Reachable two ways — Home's Services carousel and Inventory — same
 * `fromHome`-driven back navigation as every other drill-down service page
 * this migration has built (`acsReturnTo`, ~line 2877): `popToTop()` when
 * `fromHome` (always lands on Home, matching `showShellView()`'s
 * unconditional behavior regardless of stack depth), plain `goBack()`
 * otherwise (Inventory is guaranteed the immediate parent then). The back
 * button's aria-label is the source's plain, static "Back" (~line 1497) —
 * preserved as-is, not synthesized into "Back to Home"/"Back to Inventory".
 */
export function AcademicContestScreen() {
  const { colors, spacing, font, fontSize } = useTheme();
  const navigation = useNavigation<NativeStackNavigationProp<RootStackParamList>>();
  const { fromHome } = useRoute<AcademicContestRouteProp>().params;

  const handleBack = () => {
    if (fromHome) navigation.popToTop();
    else navigation.goBack();
  };

  const handleRequest = () => {
    showToast('Assistance request sent — the CICS Student Council will follow up.', 'success');
  };

  return (
    <Screen scroll edges={['top']} contentStyle={{ paddingBottom: 26 }}>
      <View style={[styles.header, { paddingHorizontal: spacing.xxl, paddingTop: spacing.md, paddingBottom: spacing.lg }]}>
        <BackButton onPress={handleBack} />
        <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.xl, color: colors.textPrimary }}>
          Academic Contest Support
        </Text>
      </View>

      <View style={{ paddingHorizontal: spacing.xxl, gap: 16 }}>
        <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.base, color: colors.textSecondary, lineHeight: fontSize.base * 1.55 }}>
          Limited financial and promotional support for CICS students representing the college in academic competitions.
        </Text>

        <Card radius="md" style={{ padding: 0, overflow: 'hidden' }}>
          {acsItems.map((item, i) => (
            <SupportRow key={item.name} item={item} isLast={i === acsItems.length - 1} />
          ))}
        </Card>

        <View
          style={[
            styles.promo,
            { borderRadius: 10, padding: 13, backgroundColor: `${colors.blueLight}14`, borderColor: `${colors.blueLight}2E` },
          ]}
        >
          <View style={styles.promoIcon}>
            <MegaphoneIcon color={colors.blueLight} size={18} />
          </View>
          <View style={styles.promoText}>
            <Text style={{ fontFamily: font.interBold, fontSize: fontSize.sm, color: colors.textPrimary, marginBottom: 3 }}>
              Competitor Promotion & Recognition
            </Text>
            <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.sm, color: colors.textSecondary, lineHeight: fontSize.sm * 1.45 }}>
              Help us support and promote CICS competitors through announcements, social media features, and recognition materials.
            </Text>
          </View>
        </View>

        <Button label="Request Assistance →" onPress={handleRequest} />
      </View>
    </Screen>
  );
}

const styles = StyleSheet.create({
  header: { flexDirection: 'row', alignItems: 'center', gap: 12 },
  promo: { flexDirection: 'row', alignItems: 'flex-start', gap: 10, borderWidth: 1 },
  promoIcon: { width: 20, height: 20, alignItems: 'center', justifyContent: 'center', flexShrink: 0, marginTop: 1 },
  promoText: { flex: 1, minWidth: 0 },
});
