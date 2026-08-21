import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { useNavigation } from '@react-navigation/native';
import type { NativeStackNavigationProp } from '@react-navigation/native-stack';
import { useTheme } from '../theme';
import { Screen } from '../components/Screen';
import { Card } from '../components/Card';
import { BackButton } from '../components/BackButton';
import { ProfileRow } from '../components/ProfileRow';
import { services } from '../data/fixtures/services';
import { openService } from '../navigation/openService';
import type { RootStackParamList } from '../navigation/types';
import { SERVICE_ICONS } from './home/icons';

/**
 * Phase 8 — Services Directory.
 *
 * Ports INDEX.HTML's `#servicesDirectoryView` (~line 1549): a full,
 * scrollable list of every service — deliberately a plain list, not another
 * carousel (the source's own comment: "not a carousel or dropdown: a full,
 * scrollable list of every service in one place"). Reached from Home's "View
 * More Services" link (Phase 4).
 *
 * Each row renders the same `services` fixture Home's carousel already uses
 * (same icon, name, description) and resolves through the exact same
 * `openService()` helper (`app/navigation/openService.ts`, extracted from
 * Home.tsx this phase) — Migration.md Phase 8's critical requirement that a
 * service opened from either entry point reaches the same destination.
 */
export function ServicesDirectoryScreen() {
  const { colors, spacing, font, fontSize } = useTheme();
  const navigation = useNavigation<NativeStackNavigationProp<RootStackParamList>>();

  return (
    <Screen scroll edges={['top']} contentStyle={{ paddingBottom: 26 }}>
      <View style={[styles.header, { paddingHorizontal: spacing.xxl, paddingTop: spacing.md, paddingBottom: spacing.lg }]}>
        <BackButton onPress={() => navigation.goBack()} accessibilityLabel="Back to Home" />
        <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.xl, color: colors.textPrimary }}>
          All Services
        </Text>
      </View>

      <Card radius="md" style={{ marginHorizontal: spacing.xxl, padding: 0, overflow: 'hidden' }}>
        {services.map((service, i) => (
          <ProfileRow
            key={service.id}
            icon={SERVICE_ICONS[service.id]}
            iconGradient={service.iconGrad}
            title={service.name}
            subtitle={service.desc}
            onPress={() => openService(navigation, service)}
            isLast={i === services.length - 1}
          />
        ))}
      </Card>
    </Screen>
  );
}

const styles = StyleSheet.create({
  header: { flexDirection: 'row', alignItems: 'center', gap: 12 },
});
