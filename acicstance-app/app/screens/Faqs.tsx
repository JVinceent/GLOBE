import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { useNavigation } from '@react-navigation/native';
import type { NativeStackNavigationProp } from '@react-navigation/native-stack';
import { useTheme } from '../theme';
import { Screen } from '../components/Screen';
import { BackButton } from '../components/BackButton';
import { faqs } from '../data/fixtures/faqs';
import { FaqItem } from './faqs/FaqItem';
import type { RootStackParamList } from '../navigation/types';

/**
 * Phase 15 — FAQs.
 *
 * Ports INDEX.HTML's `#faqsView` (~line 1604): the intro line and the
 * independent accordion list (`faqs`, ~line 3469-3494 — each row opens/
 * closes on its own, no single-open-at-a-time behavior). Single entry
 * point, reached only from Home's Quick Access "FAQs" tile (`qaFaqsBtn`),
 * so the back button always lands on Home (`closeFaqs()`, ~line 2004-2008,
 * unconditionally calls `showShellView('homeView','navHome')`).
 */
export function FaqsScreen() {
  const { colors, spacing, font, fontSize } = useTheme();
  const navigation = useNavigation<NativeStackNavigationProp<RootStackParamList>>();

  return (
    <Screen scroll edges={['top']} contentStyle={{ paddingBottom: 26 }}>
      <View style={[styles.header, { paddingHorizontal: spacing.xxl, paddingTop: spacing.md, paddingBottom: spacing.lg }]}>
        <BackButton onPress={() => navigation.popToTop()} accessibilityLabel="Back to Home" />
        <Text style={{ fontFamily: font.poppinsExtraBold, fontSize: fontSize.xl, color: colors.textPrimary }}>
          FAQs
        </Text>
      </View>

      <View style={{ paddingHorizontal: spacing.xxl, gap: 14 }}>
        <Text style={{ fontFamily: font.interRegular, fontSize: fontSize.base, color: colors.textSecondary, lineHeight: fontSize.base * 1.55 }}>
          Quick answers about aCICST Points, services, and inventory.
        </Text>

        <View style={{ gap: 10 }}>
          {faqs.map((faq) => (
            <FaqItem key={faq.id} faq={faq} />
          ))}
        </View>
      </View>
    </Screen>
  );
}

const styles = StyleSheet.create({
  header: { flexDirection: 'row', alignItems: 'center', gap: 12 },
});
