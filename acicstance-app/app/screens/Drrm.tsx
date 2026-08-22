import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import Svg, { Circle, Line } from 'react-native-svg';
import { useNavigation, useRoute } from '@react-navigation/native';
import type { NativeStackNavigationProp } from '@react-navigation/native-stack';
import type { RouteProp } from '@react-navigation/native';
import { useTheme } from '../theme';
import { Screen } from '../components/Screen';
import { BackButton } from '../components/BackButton';
import { showToast } from '../state/toastStore';
import { drrmQuickActionsData, drrmResources } from '../data/fixtures/drrm';
import { EmergencyButton } from './drrm/EmergencyButton';
import { QuickActionGrid } from './drrm/QuickActionGrid';
import { ResourceChipGrid } from './drrm/ResourceChipGrid';
import type { RootStackParamList } from '../navigation/types';
import type { QuickActionItem } from '../data/types';

type DrrmRouteProp = RouteProp<RootStackParamList, 'Drrm'>;

/**
 * Phase 14 — DRRM-Related Assistance.
 *
 * Ports INDEX.HTML's `#drrmView` (~line 1519): "action-first" per the
 * source's own comment — the emergency button and immediate-assistance
 * notice render above everything else, Quick Actions come next, and the
 * resource grid is a plain, non-interactive reference list kept
 * deliberately last (~line 2905-2907). The emergency button and all three
 * Quick Actions are explicit prototype stubs (`showToast(... + " — this
 * screen isn't built yet.")`, ~line 2920/2941) — Migration.md is explicit:
 * do not invent destination screens for any of them.
 *
 * Reachable two ways — Home's Services carousel and Inventory — same
 * `fromHome`-driven back navigation as Academic Contest Support and every
 * other drill-down service page this migration has built (`drrmReturnTo`,
 * ~line 2947): `popToTop()` when `fromHome`, plain `goBack()` otherwise. The
 * back button's aria-label is the source's plain, static "Back" (~line
 * 1521).
 */
export function DrrmScreen() {
  const { colors, spacing, font, fontSize } = useTheme();
  const navigation = useNavigation<NativeStackNavigationProp<RootStackParamList>>();
  const { fromHome } = useRoute<DrrmRouteProp>().params;

  const handleBack = () => {
    if (fromHome) navigation.popToTop();
    else navigation.goBack();
  };

  const handleEmergency = () => {
    showToast('Connecting you to the ACICStance Corner emergency support team — this screen isn’t built yet.', 'error');
  };

  const handleQuickAction = (item: QuickActionItem) => {
    showToast(`${item.label} — this screen isn’t built yet.`);
  };

  return (
    <Screen scroll edges={['top']} contentStyle={{ paddingBottom: 26 }}>
      <View style={[styles.header, { paddingHorizontal: spacing.xxl, paddingTop: spacing.md, paddingBottom: spacing.lg }]}>
        <BackButton onPress={handleBack} />
        <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.xl, color: colors.textPrimary }}>
          DRRM-Related Assistance
        </Text>
      </View>

      <View style={{ paddingHorizontal: spacing.xxl, gap: 14 }}>
        <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.base, color: colors.textSecondary, lineHeight: fontSize.base * 1.55 }}>
          Emergency support and resources for disaster preparedness and response.
        </Text>

        <EmergencyButton onPress={handleEmergency} />

        <View
          style={[
            styles.notice,
            { borderRadius: 10, padding: 13, backgroundColor: `${colors.emergency}1A`, borderColor: `${colors.emergency}40` },
          ]}
        >
          <View style={styles.noticeIcon}>
            <Svg width={18} height={18} viewBox="0 0 24 24" fill="none" stroke={colors.emergency} strokeWidth={1.8}>
              <Circle cx={12} cy={12} r={9} />
              <Line x1={12} y1={8} x2={12} y2={13} />
              <Circle cx={12} cy={16.4} r={0.1} fill={colors.emergency} />
            </Svg>
          </View>
          <View style={styles.noticeText}>
            <Text style={{ fontFamily: font.interBold, fontSize: fontSize.md, color: colors.textPrimary, marginBottom: 2 }}>
              Need immediate assistance?
            </Text>
            <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.sm, color: colors.textSecondary, lineHeight: fontSize.sm * 1.45 }}>
              Contact the ACICStance Corner emergency support team or proceed to the designated emergency area.
            </Text>
          </View>
        </View>

        <View style={{ gap: 8 }}>
          <Text style={{ fontFamily: font.interBold, fontSize: 10.5, color: colors.textTertiary, textTransform: 'uppercase', letterSpacing: 1 }}>
            Quick Actions
          </Text>
          <QuickActionGrid items={drrmQuickActionsData} onPress={handleQuickAction} />
        </View>

        <View style={{ gap: 8 }}>
          <Text style={{ fontFamily: font.interBold, fontSize: 10.5, color: colors.textTertiary, textTransform: 'uppercase', letterSpacing: 1 }}>
            Available Emergency Resources
          </Text>
          <ResourceChipGrid items={drrmResources} />
        </View>
      </View>
    </Screen>
  );
}

const styles = StyleSheet.create({
  header: { flexDirection: 'row', alignItems: 'center', gap: 12 },
  notice: { flexDirection: 'row', alignItems: 'flex-start', gap: 10, borderWidth: 1 },
  noticeIcon: { width: 18, height: 18, alignItems: 'center', justifyContent: 'center', flexShrink: 0, marginTop: 1 },
  noticeText: { flex: 1, minWidth: 0 },
});
