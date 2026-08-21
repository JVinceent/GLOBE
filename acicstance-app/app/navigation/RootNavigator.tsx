import React from 'react';
import { createNativeStackNavigator } from '@react-navigation/native-stack';
import { TabNavigator } from './TabNavigator';
import {
  SplashScreen,
  AuthScreen,
  OnboardingScreen,
  ServicesDirectoryScreen,
  InventoryScreen,
  CategoryDetailScreen,
  ItemDetailScreen,
  PrintingScreen,
  SchoolSuppliesScreen,
  HygieneScreen,
  ReviewerHubScreen,
  AcademicContestScreen,
  DrrmScreen,
  FaqsScreen,
  EventsListScreen,
  EventDetailScreen,
  FeedbackScreen,
} from '../screens';
import type { RootStackParamList } from './types';

const Stack = createNativeStackNavigator<RootStackParamList>();

/**
 * Root navigation graph — see app/navigation/types.ts for the full route -> phase
 * map and the reasoning behind the Tabs-plus-siblings shape. Splash (Phase 1),
 * Auth (Phase 2), and Onboarding (Phase 3) are real; every other screen here is
 * still `PlaceholderScreen`-backed (Phase 0/4+).
 *
 * `initialRouteName` is explicit (not just "first screen wins") because it IS
 * the source's whole initial-routing decision: every load starts at Splash and
 * always lands on Auth next — there's no persisted session to branch on (the
 * source has no localStorage at all, see Migration.md Phase 2's "local fixture
 * authentication" note).
 *
 * Splash->Auth->Onboarding->Tabs are all one-way hand-offs in the source (no
 * back button, no swipe-back, and the source's own `enterHome()`/
 * `enterOnboarding()` never restore a previous view) — each uses
 * `navigation.replace` plus a fade transition with the back-gesture disabled,
 * rather than a push.
 */
export function RootNavigator() {
  return (
    <Stack.Navigator initialRouteName="Splash" screenOptions={{ headerShown: false }}>
      <Stack.Screen name="Splash" component={SplashScreen} />
      <Stack.Screen name="Auth" component={AuthScreen} options={{ animation: 'fade', gestureEnabled: false }} />
      <Stack.Screen name="Onboarding" component={OnboardingScreen} options={{ animation: 'fade', gestureEnabled: false }} />
      <Stack.Screen name="Tabs" component={TabNavigator} options={{ animation: 'fade', gestureEnabled: false }} />

      <Stack.Screen name="ServicesDirectory" component={ServicesDirectoryScreen} />
      <Stack.Screen name="Inventory" component={InventoryScreen} />
      <Stack.Screen name="CategoryDetail" component={CategoryDetailScreen} />
      <Stack.Screen name="ItemDetail" component={ItemDetailScreen} />
      <Stack.Screen name="Printing" component={PrintingScreen} />
      <Stack.Screen name="SchoolSupplies" component={SchoolSuppliesScreen} />
      <Stack.Screen name="Hygiene" component={HygieneScreen} />
      <Stack.Screen name="ReviewerHub" component={ReviewerHubScreen} />
      <Stack.Screen name="AcademicContest" component={AcademicContestScreen} />
      <Stack.Screen name="Drrm" component={DrrmScreen} />
      <Stack.Screen name="Faqs" component={FaqsScreen} />
      <Stack.Screen name="EventsList" component={EventsListScreen} />
      <Stack.Screen name="EventDetail" component={EventDetailScreen} />
      <Stack.Screen name="Feedback" component={FeedbackScreen} />
    </Stack.Navigator>
  );
}
