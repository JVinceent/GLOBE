import { showToast } from '../state/toastStore';
import type { Service } from '../data/types';
import type { RootStackParamList } from './types';

/**
 * The minimal shape this helper needs from a navigation prop — just
 * `navigate` targeting a root-stack route. Deliberately not typed as
 * `NavigationProp<RootStackParamList>` (react-navigation's own branded types
 * make that reject BOTH callers structurally: Home's composite tab+stack
 * prop, and ServicesDirectory's plain stack prop, are each incompatible with
 * the other's exact branded shape even though both really do support
 * `navigate('Printing')` etc. at runtime). A small structural interface
 * sidesteps that and both callers satisfy it.
 */
interface ServiceNavigator {
  navigate<RouteName extends keyof RootStackParamList>(
    ...args: undefined extends RootStackParamList[RouteName]
      ? [screen: RouteName] | [screen: RouteName, params: RootStackParamList[RouteName]]
      : [screen: RouteName, params: RootStackParamList[RouteName]]
  ): void;
}

/**
 * Ports the source's `openServiceByIndex()` (~line 1887 of INDEX.HTML) — ONE
 * function the source calls identically from the Home carousel's card click
 * handler AND the "All Services" directory row click handler, so a service
 * always resolves to the same destination no matter which entry point opened
 * it (Migration.md Phase 8's critical behavior). Extracted here (out of
 * Home.tsx, which originally inlined this in Phase 4 with a comment flagging
 * it for this exact extraction) so both `HomeScreen` and
 * `ServicesDirectoryScreen` call the SAME implementation rather than two
 * copies that could drift.
 *
 * The `{ fromHome: true }` param passed for Hygiene/ReviewerHub/
 * AcademicContest/Drrm is not a "which entry point" flag — the source's own
 * `openServiceByIndex()` passes the same fixed `true` unconditionally from
 * both call sites (`openHygieneGranting(true)`, etc., ~line 1888-1893), so
 * this helper does too.
 */
export function openService(navigation: ServiceNavigator, service: Service) {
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
}
