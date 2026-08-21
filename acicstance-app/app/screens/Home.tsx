import React from 'react';
import { Image, StyleSheet, Text, View } from 'react-native';
import { useNavigation } from '@react-navigation/native';
import type { CompositeNavigationProp } from '@react-navigation/native';
import type { BottomTabNavigationProp } from '@react-navigation/bottom-tabs';
import type { NativeStackNavigationProp } from '@react-navigation/native-stack';
import { useTheme } from '../theme';
import { Screen } from '../components/Screen';
import { SectionHeader } from '../components/SectionHeader';
import { showToast } from '../state/toastStore';
import { services } from '../data/fixtures/services';
import { events } from '../data/fixtures/events';
import { redeemOptions, userPoints } from '../data/fixtures/rewards';
import type { EventItem } from '../data/types';
import type { RootStackParamList, TabParamList } from '../navigation/types';
import { Reveal } from './home/Reveal';
import { PointsCard } from './home/PointsCard';
import { QuickAccess } from './home/QuickAccess';
import { ServicesCarousel } from './home/ServicesCarousel';
import { EventsSection } from './home/EventsSection';

const BRAND_LOGO = require('../assets/brand/logo-mark.png');

type HomeNavigationProp = CompositeNavigationProp<
  BottomTabNavigationProp<TabParamList, 'Home'>,
  NativeStackNavigationProp<RootStackParamList>
>;

/**
 * Phase 4 — Home Shell.
 *
 * Ports INDEX.HTML's `#homeView` + `#homeTopStrip` (~line 1063): the top
 * brand strip, aCICSt Points card, Quick Access grid, Services carousel, and
 * "Check This Out" events module. Home is not a landing page — every card
 * here is an entry point into a screen a later phase builds (Inventory,
 * Rewards, FAQs, each service, Services directory, Events).
 */
export function HomeScreen() {
  const { colors, spacing, font, fontSize } = useTheme();
  const navigation = useNavigation<HomeNavigationProp>();

  const affordableRewards = redeemOptions.filter((opt) => userPoints >= opt.costPts).length;

  const goToRewards = () => navigation.navigate('Rewards');

  // Ports `openServiceByIndex()` (~line 1887): shared by the carousel AND the
  // All Services directory (Phase 8) — same index, same destination, per
  // Migration.md Phase 8's "same destination from either entry point" rule.
  const openService = (index: number) => {
    const service = services[index];
    if (!service.route) {
      showToast(`${service.name}— this screen isn’t built yet.`);
      return;
    }
    switch (service.route) {
      case 'printing':
        navigation.navigate('Printing');
        return;
      case 'schoolSupplies':
        navigation.navigate('SchoolSupplies');
        return;
      case 'hygiene':
        navigation.navigate('Hygiene', { fromHome: true });
        return;
      case 'reviewerHub':
        navigation.navigate('ReviewerHub', { fromHome: true });
        return;
      case 'academicContest':
        navigation.navigate('AcademicContest', { fromHome: true });
        return;
      case 'drrm':
        navigation.navigate('Drrm', { fromHome: true });
        return;
    }
  };

  const openEvent = (event: EventItem) => navigation.navigate('EventDetail', { eventId: event.id });

  return (
    <Screen scroll edges={['top']} contentStyle={{ paddingBottom: 110 }}>
      <Reveal fromY={-8} delay={0}>
        <View style={[styles.topStrip, { paddingHorizontal: spacing.xxl }]}>
          <Image source={BRAND_LOGO} style={styles.topStripLogo} resizeMode="contain" />
          <Text style={{ fontFamily: font.poppinsBold, fontSize: fontSize.md, color: colors.textPrimary }}>
            aCICStance Corner
          </Text>
        </View>
      </Reveal>

      <Reveal fromY={14} delay={140}>
        <PointsCard points={userPoints} rewardsAvailable={affordableRewards} onPress={goToRewards} />
      </Reveal>

      <Reveal fromY={6} delay={220}>
        <SectionHeader title="Quick Access" variant="small" />
      </Reveal>
      <Reveal fromY={14} delay={260}>
        <QuickAccess
          onInventory={() => navigation.navigate('Inventory')}
          onRewardHistory={() => navigation.navigate('Rewards')}
          onFaqs={() => navigation.navigate('Faqs')}
        />
      </Reveal>

      <Reveal fromY={6} delay={300}>
        <SectionHeader
          title="Services"
          variant="small"
          actionLabel="View More Services"
          onAction={() => navigation.navigate('ServicesDirectory')}
        />
      </Reveal>
      <Reveal fromX={24} delay={340}>
        <ServicesCarousel services={services} onOpen={openService} />
      </Reveal>

      <Reveal fromX={20} delay={380}>
        <EventsSection
          events={events}
          onOpen={openEvent}
          onViewMore={() => navigation.navigate('EventsList')}
        />
      </Reveal>
    </Screen>
  );
}

const styles = StyleSheet.create({
  topStrip: { flexDirection: 'row', alignItems: 'center', gap: 9, paddingTop: 6, paddingBottom: 10 },
  topStripLogo: { width: 26, height: 26 },
});
