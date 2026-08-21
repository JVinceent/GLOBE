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
 * map and the reasoning behind the Tabs-plus-siblings shape. Every screen here is
 * still `PlaceholderScreen`-backed (Phase 0); only the graph itself is real.
 */
export function RootNavigator() {
  return (
    <Stack.Navigator screenOptions={{ headerShown: false }}>
      <Stack.Screen name="Splash" component={SplashScreen} />
      <Stack.Screen name="Auth" component={AuthScreen} />
      <Stack.Screen name="Onboarding" component={OnboardingScreen} />
      <Stack.Screen name="Tabs" component={TabNavigator} />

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
