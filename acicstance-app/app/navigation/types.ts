import type { NavigatorScreenParams } from '@react-navigation/native';

/**
 * Navigation hierarchy, established in Phase 0 ahead of any feature screen. Mirrors
 * INDEX.HTML's own structure:
 *   - Splash -> Auth -> Onboarding run once, in a plain stack (no back-swipe to Auth
 *     once past onboarding, matching the source's one-way `enterOnboarding()`/
 *     `enterHome()` transitions).
 *   - Tabs (`showShellView()` in the source) holds the four bottom-nav destinations.
 *   - Every drill-down screen the source reaches via an `openX()/closeX()` pair
 *     (Feedback, Printing, School Supplies, Inventory, ...) is a sibling pushed on
 *     top of Tabs, which is exactly how the source hides `.bottom-nav` while one is
 *     open — pushing a stack screen outside the tab navigator does the same for free.
 *
 * Screens are intentionally NOT implemented yet (Phase 0 = foundation only). Each
 * route below is wired to a placeholder in app/screens/_placeholders until its
 * owning phase migrates it — see each screen file's phase comment.
 */
export type RootStackParamList = {
  Splash: undefined; // Phase 1
  Auth: undefined; // Phase 2
  Onboarding: undefined; // Phase 3
  Tabs: NavigatorScreenParams<TabParamList>; // Phase 4

  // Drill-downs (pushed over Tabs; each hides the bottom nav same as the source)
  ServicesDirectory: undefined; // Phase 8
  Inventory: undefined; // Phase 9
  CategoryDetail: { categoryId: string }; // Phase 10
  ItemDetail: { categoryId: string; itemName: string }; // Phase 10
  Printing: undefined; // Phase 11
  SchoolSupplies: undefined; // Phase 12
  Hygiene: { fromHome: boolean }; // Phase 13
  ReviewerHub: { fromHome: boolean }; // Phase 13
  AcademicContest: { fromHome: boolean }; // Phase 14
  Drrm: { fromHome: boolean }; // Phase 14
  Faqs: undefined; // Phase 15
  EventsList: undefined; // Phase 15
  // `fromList` mirrors the `fromHome` pattern (Phase 13/14) but inverted: it's
  // Event Detail's own back-button target — `true` when opened from the All
  // Events list (closes back to that list), `false` when opened directly from
  // Home's "Check This Out" row (closes back to Home).
  EventDetail: { eventId: string; fromList: boolean }; // Phase 15
  Feedback: undefined; // Phase 16
};

export type TabParamList = {
  Home: undefined; // Phase 4
  Inbox: undefined; // Phase 5 (Now Serving + Transaction History)
  Rewards: undefined; // Phase 6
  Profile: undefined; // Phase 7
};

declare global {
  // eslint-disable-next-line @typescript-eslint/no-namespace
  namespace ReactNavigation {
    interface RootParamList extends RootStackParamList {}
  }
}
