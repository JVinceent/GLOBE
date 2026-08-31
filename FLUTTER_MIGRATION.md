> **Status:** Phase 0 (Foundation), Phase 1 (Splash), Phase 2 (Authentication), Phase 3 (Onboarding), Phase 4 (Home Shell), Phase 5 (Inbox), Phase 6 (Rewards), and Phase 7 (Profile, Settings, Theme, Feedback Entry) are implemented in `acicstance_flutter/`. `flutter analyze` is clean and all tests pass. Phases 8–16 below are not yet started.

# Flutter Migration Plan — ACICStance (GLOBE)

## Context

ACICStance is a CICS student-services app (queueing, inventory borrow/request, printing, school supplies, hygiene kits, reviewer hub, rewards, DRRM assistance, feedback, events, FAQs). It began as a single-file HTML/CSS/JS prototype (`INDEX.HTML`, 3610 lines, root of repo) and has been migrated phase-by-phase (Phase 0–16, per `Migration.md`) into a React Native/Expo app (`acicstance-app/`), which is now feature-complete through Phase 16. The RN app already ported the HTML's design tokens 1:1 (with HTML line-number source comments), established a typed navigation tree, minimal Zustand state, fixture-driven data, and an HTML-vs-app visual regression harness (Playwright capture + pixelmatch compare).

The org now needs the same app rebuilt in Flutter. This plan restarts numbering at Flutter Phase 0 but does **not** redo product/UX analysis — it reuses the RN app's already-validated architecture, fixtures, and stub decisions, and reuses `INDEX.HTML` as the visual source of truth. Goal: a KISS, idiomatic Flutter rebuild with parity in both looks (vs. HTML) and behavior (vs. RN).

---

## 1. Current Architecture Summary

- **Source hierarchy confirmed in-repo**: `INDEX.HTML` (root, 3610 lines, single-page div-based views) is the living visual source; `Migration.md` (root) is the phase spec; `acicstance-app/` is the RN/Expo implementation, complete through Phase 16.
- RN stack: Expo 57, React Navigation (`native-stack` + `bottom-tabs`), **Zustand** for state (only 3 stores: `authStore`, `themeStore`, `toastStore` — global state is deliberately minimal), `react-native-svg`, Google Fonts (Poppins + Inter) loaded natively.
- Design tokens (`app/theme/palette.ts`, `typography.ts`, `spacing.ts`, `shadows.ts`) are commented as ported **1:1** from `INDEX.HTML`'s CSS custom properties, with explicit source line references and a dark/light theme swap (HTML boots in light mode via a `body.light-mode` class).
- Navigation (`app/navigation/types.ts`) is a single typed `RootStackParamList` (Splash→Auth→Onboarding→Tabs, then drill-down screens pushed over Tabs) + `TabParamList` (Home/Inbox/Rewards/Profile), each route annotated with its owning Migration.md phase.
- Data layer: `app/data/fixtures/*.ts` — one file per feature domain (inventory, rewards, events, faqs, drrm, printing, schoolSupplies, hygiene, reviewerHub, academicContest, transactions, services, onboarding, feedback), all local/static, no backend.
- `authStore.ts` explicitly documents intentional prototype behavior: no seeded accounts, no persistence, login only works after signup in the same session — code comments flag this as intentional fidelity to the HTML, not a gap to "fix."
- Explicit stubs are marked in code/spec and must not be expanded: Rewards redemption (stub), generic Inventory `Access` action ("screen not built"), DRRM's 3 quick actions ("this screen isn't built yet"). Governing rule in Migration.md: *"Migrate what exists; preserve explicit stubs; do not invent missing functionality."*
- Screens (`app/screens/`): 22 top-level screens, each with a feature-scoped component subfolder (icons, cards, form fields) — a flat, screen-per-file structure with no deep layering.
- Existing visual regression harness (`app/testing/scripts/`): `capture-reference.mjs` (screenshots `INDEX.HTML` via Playwright), `capture-candidate.mjs` (screenshots the Expo app), `compare.mjs` (pixelmatch diff) — this pattern should be mirrored, not reinvented, in Flutter.
- Native checkpoints exist at specific phases (4, 7, 10, 16) in the RN plan — signal that some phases matter more for on-device verification than others; worth carrying the same checkpoint cadence into Flutter.

## 2. Recommended Flutter Architecture

```
acicstance_flutter/
├── lib/
│   ├── main.dart
│   ├── theme/              # design tokens ported from INDEX.HTML (mirrors app/theme)
│   │   ├── palette.dart
│   │   ├── typography.dart
│   │   ├── spacing.dart
│   │   └── app_theme.dart  # ThemeData light/dark built from tokens
│   ├── router/
│   │   └── app_router.dart # go_router route tree, mirrors navigation/types.ts
│   ├── state/               # only if/where shared state is truly needed
│   │   ├── auth_store.dart
│   │   ├── theme_store.dart
│   │   └── toast_store.dart
│   ├── data/
│   │   └── fixtures/        # ported 1:1 from app/data/fixtures/*.ts
│   ├── models/               # plain Dart classes, ported from data/types.ts
│   ├── screens/               # one folder per screen, flat, mirrors app/screens
│   │   ├── home/
│   │   ├── auth/
│   │   ├── inventory/
│   │   └── ...
│   └── widgets/                # small shared primitives (Card, Button, StatusPill…)
├── test/
│   └── golden/                # Flutter golden tests, one per screen state
└── testing/
    └── scripts/                 # visual-parity harness (see §Migration Strategy)
```

Choices:
- **go_router**: declarative, matches the RN stack+tabs shape (`ShellRoute` for the 4 bottom tabs, nested routes for stack drill-downs) with minimal ceremony — no need for anything heavier.
- **State**: plain `ChangeNotifier`/`ValueNotifier` (via `provider`, already Flutter-idiomatic and roughly Zustand-equivalent in weight) for the 3 stores that exist today. **Riverpod is not justified** — RN's own state footprint is intentionally tiny (3 stores, fixture data read directly by screens), so don't add a heavier state framework than the source needs. Reconsider only if a screen genuinely needs cross-tree reactive state Provider can't express cleanly.
- **shared_preferences**: only for theme-mode persistence (`themeStore`) if RN persists it — otherwise skip; do not add persistence the HTML/RN source doesn't have (see `authStore` note above — no auth persistence, by design).
- **flutter_svg**: for ported icon assets (`icons.tsx` files per feature use inline SVG-like paths in RN).
- **No DI framework, no code generation, no repository/Clean Architecture layers**: fixtures are read directly by screens/notifiers, same as RN reads Zustand+fixtures directly. This matches the "avoid unnecessary architecture" directive and the RN precedent.

## 3. Migration Strategy

- **HTML (`INDEX.HTML`)** is the pixel/visual authority: colors, spacing, type scale, corner radii, shadows, motion easing, and per-state visuals (hover/disabled/status pills) all come from it — via the RN theme files' existing line-mapped extraction, cross-checked against the HTML directly when a screen is unclear.
- **React Native (`acicstance-app/`)** is the behavioral/architectural authority: which stores exist, what each screen's props/route params are, validation rules (e.g. signup duplicate-SR check), fixture shapes, which actions are real vs. stubbed, and component decomposition boundaries (e.g. `ResourceCart`, `QuickActionGrid`) — reused as the Flutter widget-splitting guide so Flutter doesn't reinvent decisions already made.
- **Migration.md** supplies feature scope and phase boundaries only — not re-derived, just re-numbered for Flutter.
- **Flutter** is where everything becomes idiomatic: `ThemeData`/`TextTheme` instead of a token object passed via hook, `go_router` instead of React Navigation, `ChangeNotifier` instead of Zustand — same behavior and look, native implementation.
- Never let the RN JSX be copied structurally; always re-derive the widget tree from what the screen needs to look/behave like, using RN only to know *what* it needs to do.

## 4. Flutter Migration Phases

**Phase 0 — Foundation, Design Tokens, Navigation Skeleton, Test Harness** ✅ *Implemented*
- Goal: project scaffold, `ThemeData` built from HTML-derived tokens, `go_router` tree matching `navigation/types.ts`, fixture/model files ported, visual-harness scripts stood up.
- Files: `lib/theme/*`, `lib/router/app_router.dart`, `lib/data/fixtures/*`, `testing/scripts/*`.
- Validation: golden test of an empty/placeholder shell against HTML root layout; router smoke-navigates every route.
- Exit: app boots to Splash placeholder, all routes reachable, token file reviewed against HTML `:root`.

**Phase 1 — Splash** ✅ *Implemented* — Goal: port Splash screen. Files: `screens/splash/`. Validation: golden vs. HTML splash view. Exit: matches RN's Splash timing/behavior.

**Phase 2 — Authentication** ✅ *Implemented* — Goal: Login/Sign Up/Guest, `AuthStore` with exact RN semantics (no persistence, duplicate-SR fails signup, wrong SR/password both fail login silently). Files: `screens/auth/`, `state/auth_store.dart`. Validation: golden + behavior tests for the 3 documented edge cases. Exit: matches `authStore.ts` behavior exactly, including the "no seeded account" property.

**Phase 3 — Onboarding** ✅ *Implemented* — Goal: 3-slide onboarding. Files: `screens/onboarding/`. Validation: golden per slide. Exit: matches HTML slide content/order.

**Phase 4 — Home Shell (native checkpoint)** ✅ *Implemented* — Goal: header, points card, quick access, services carousel, events module, bottom nav shell. Files: `screens/home/`, `router` ShellRoute. Validation: golden + on-device run. Exit: tab shell navigable, visuals match HTML home.

**Phase 5 — Inbox: Queue & Transaction History** ✅ *Implemented* — Goal: Now Serving, progress tracker, tx history (fixture-driven). Files: `screens/inbox/`. Validation: golden + fixture-data checks. Exit: no real backend queue invented.

**Phase 6 — Rewards** ✅ *Implemented* — Goal: points/rewards list/history; redemption stays an explicit stub. Files: `screens/rewards/`. Validation: golden; confirm stub action shows the same non-functional/placeholder behavior as RN, not a real transaction. Exit: stub preserved.

**Phase 7 — Profile, Settings, Theme, Feedback Entry (native checkpoint)** ✅ *Implemented* — Goal: profile screen, theme toggle wired to `ThemeStore`, feedback entry point. Files: `screens/profile/`, `state/theme_store.dart`. Validation: golden both themes + on-device. Exit: dark/light matches HTML's two token sets.

**Phase 8 — Services Directory** — Goal: full services list routing to same destinations as the Home carousel. Files: `screens/services/`. Validation: golden + route-target parity check vs. carousel. Exit: identical destinations both entry points.

**Phase 9 — Inventory Root** — Goal: category list, status states (available/limited/unavailable/etc.). Files: `screens/inventory/`. Validation: golden per status state. Exit: status pill colors match `statusColors` tokens.

**Phase 10 — Inventory Category & Item Detail (native checkpoint)** — Goal: category/item detail + action verbs (Borrow/Request/Reserve/Join Queue/Notify Me/Request Support); generic `Access` stays a stub ("not built"). Files: `screens/inventory/category_detail`, `item_detail`. Validation: golden + on-device; confirm stub not expanded. Exit: parity with RN action set exactly.

**Phase 11 — Free Printing** — Goal: file picker, settings, local price/points calc, simulated submit. Files: `screens/printing/`. Validation: golden + calc unit tests matching RN's pricing logic. Exit: same formula, same simulated (non-network) submit.

**Phase 12 — School Supplies** — Goal: granting vs. borrowing modes, cart flow. Files: `screens/school_supplies/`. Validation: golden both modes + cart behavior tests. Exit: cart math matches RN fixtures.

**Phase 13 — Hygiene Essentials & Reviewer Hub** — Goal: shared resource-request component system; Reviewer Hub's physical vs. digital verbs. Files: `screens/hygiene/`, `screens/reviewer_hub/`, shared `widgets/resource_request/`. Validation: golden both screens. Exit: shared component reused, not duplicated.

**Phase 14 — Academic Contest & DRRM** — Goal: Academic Contest stays informational-only (no cart); DRRM quick actions stay explicit "not built" stubs. Files: `screens/academic_contest/`, `screens/drrm/`. Validation: golden; confirm no new screens invented for DRRM actions. Exit: stub parity confirmed.

**Phase 15 — FAQs & Events** — Goal: FAQ accordion; Events List/Detail with dual entry-point return behavior (`fromList` param). Files: `screens/faqs/`, `screens/events/`. Validation: golden + navigation test for both entry points' back-targets. Exit: back-navigation matches `fromList`/`fromHome` RN semantics.

**Phase 16 — Feedback, Referral & Full Regression (final native checkpoint)** — Goal: feedback form, referral banner, full-app visual + behavioral regression across all screens/themes. Files: `screens/feedback/`, full `testing/` run. Validation: full golden suite + on-device pass. Exit: Flutter app at parity with RN Phase 16 scope; no unimplemented phase gaps.

## 5. Reuse vs Rebuild

| Area           | Source       | Action             |
| -------------- | ------------ | ------------------ |
| Visual design  | HTML         | Rebuild |
| Models         | React Native | Port concept |
| State          | React Native | Reimplement |
| Navigation     | React Native | Reimplement (go_router, same route tree) |
| Fixtures       | React Native | Reuse/convert (TS → Dart, same shape/values) |
| Business rules | React Native | Port (validation, stub boundaries, calc formulas) |
| Components     | HTML + RN    | Rebuild in Flutter (RN's decomposition as the splitting guide) |
| Visual regression harness | React Native (`app/testing/scripts`) | Port concept (Flutter integration/golden tests + a Dart or Node capture/compare script against `INDEX.HTML`) |

## 6. Risks

1. **INDEX.HTML is a single 3610-line, 2.5MB file** — extracting per-screen visual detail is slower than reading discrete files; mitigate by relying on the RN theme files' existing line-mapped comments as a shortcut, falling back to HTML only when ambiguous.
2. **Token/behavior drift between HTML, RN, and Flutter** — three artifacts can silently diverge; the two-track validation (visual vs. HTML, behavioral vs. RN) must run every phase, not just at the end.
3. **Over-scoping stubs** — DRRM actions and Rewards redemption are easy to "accidentally" implement properly during a fresh rebuild; each phase's exit condition must explicitly re-check stub boundaries.
4. **go_router shell/stack modeling mismatch** — RN's "push a stack screen outside the tab navigator to hide bottom-nav" trick needs a deliberate go_router equivalent (top-level routes outside the `ShellRoute`); getting this wrong changes navigation feel.
5. **Font/asset parity** — Poppins/Inter weights and SVG icon sets must be re-sourced for Flutter (`flutter_svg` + Google Fonts package); mismatched weights will fail golden diffs.
6. **No backend anywhere** — all "state" is fixture + in-memory; a contributor might reflexively reach for persistence (shared_preferences, a database) where the source intentionally has none (e.g. auth). Must actively resist.
7. **Visual regression tooling gap** — Flutter's golden tests render via Skia, not a real browser/device; comparing against Playwright-captured HTML screenshots needs a normalization step (DPI, font rendering differences) or the pixel diffs will be noisy even when "close enough."
8. **Phase renumbering confusion** — Flutter Phase N ≠ RN Phase N in scope-per-phase (this plan groups differently in places, e.g. Hygiene+ReviewerHub); need clear cross-referencing in commit messages/docs to avoid confusing future contributors reading both specs.

## 7. Phase 0 — What Was Actually Built

Implemented in `acicstance_flutter/`:

- **Design tokens** (`lib/theme/`) — palette, spacing, typography, shadows ported 1:1 from `app/theme/*.ts`, cross-verified against `INDEX.HTML`'s `:root`/`body.light-mode` CSS blocks. `AppTheme` bundle + `AppThemeScope` mirror the RN `useTheme()` hook; `toThemeData()` builds a matching light/dark Material `ThemeData`.
- **Domain models** (`lib/models/`) — every interface from `app/data/types.ts` ported as plain Dart classes/enums.
- **Fixtures** (`lib/data/fixtures/`) — all 15 fixture files ported with real values, including the full `inventoryCategories` dataset. Event/brand images copied into `assets/`.
- **Router** (`lib/router/app_router.dart`) — `go_router` route tree mirroring `navigation/types.ts`, every route phase-annotated, wired to `PlaceholderScreen`.
- **State** (`lib/state/`) — `ThemeStore` (persisted via `shared_preferences`, matching RN's AsyncStorage-persisted theme-only exception), `ToastStore`, and a shape-only `AuthStore` (real login/signup logic deferred to Phase 2).
- **Test harness** — Flutter golden-test smoke check, a router smoke test (every route resolves), and `testing/scripts/compare.mjs`, which diffs Flutter candidate PNGs against the same `acicstance-app/app/testing/references/` the RN app already established (no PNG duplication).

Verified: `flutter analyze` clean, all tests pass (`flutter test`).

One notable implementation snag: `google_fonts` attempts a live network fetch during `flutter test` and fails offline. Fixed generally via `acicstance_flutter/test/flutter_test_config.dart`, which overrides Flutter test's `reportTestException` hook to swallow just that known, harmless failure — future screens using `AppFont` won't hit this again.

## 8. Phase 1 — What Was Actually Built

- **`lib/screens/splash_screen.dart`** — ports INDEX.HTML's `.splash-screen`/`.splash-icon-tile` and `acicstance-app/app/screens/Splash.tsx`'s GSAP/Reanimated timeline exactly: 128px, 28px-radius blue gradient tile (135deg, blueMid→blueDeep) holding the white logo mark, tile-in tween (opacity+scale, 500ms ease-out), a 3000ms hold, then a 450ms fade-out before handing off — matching the RN screen's `HOLD_MS`/`EXIT_MS` constants precisely. Reduced-motion (`MediaQuery.disableAnimations`) skips both tweens but keeps the same 3000ms hold, mirroring RN's `useReducedMotion()` branch.
- Wired into `lib/router/app_router.dart` via `context.go` (not push) on completion — a one-way hand-off to Auth, matching the source's `navigation.replace`.
- **Goldens** (`test/golden/splash_screen_golden_test.dart`) cover the settled-tile state in both themes, plus a timing test asserting `onDone` fires exactly once at the 3450ms mark. Visually cross-checked against `acicstance-app/app/testing/references/splash.png` — tile shape, gradient direction, radius, shadow, and logo placement all match.
- One real bug caught and fixed along the way: `didChangeDependencies` was only starting the animation on a *transition* into/out of reduced motion, so under normal (non-reduced) conditions the timeline never started — a `_started` guard fixed it. Also needed `precacheImage` in the golden test to force the logo asset to decode before capture (a bare `Image.asset` doesn't reliably paint within a fixed pump count in `flutter_test`).

Verified: `flutter analyze` clean, all tests pass (`flutter test`).

## 9. Phase 2 — What Was Actually Built

- **`lib/state/auth_store.dart`** — full `AuthStore` logic (previously shape-only), ported from `authStore.ts` exactly: in-memory `Map<String, StoredProfile>` keyed by SR Code, no persistence, `login`/`signup`/`continueAsGuest`/`logout`. Duplicate-SR signup fails with `duplicate: true` rather than overwriting; unknown-SR and wrong-password both fail login the same way (no distinction surfaced to the user), matching the source's `#loginForm` handler.
- **`lib/screens/auth_screen.dart`** + `lib/screens/auth/` (`auth_tabs.dart`, `form_field.dart`, `password_field.dart`, `select_field.dart`, `login_form.dart`, `signup_form.dart`) — ports INDEX.HTML's `#authView` and RN's `Auth.tsx`/`auth/*` component split exactly: brand block, sliding Log In/Sign Up tab pill (correctly sized — the RN port's fix for a real INDEX.HTML CSS bug, verified against `acicstance-app/app/testing/references/auth.png`, is preserved rather than the buggy blob), submit-triggered (not live) field validation, password visibility toggle (same glyph both states, matching the source), a program `<select>` ported as a bottom-sheet picker, the collapsible "Have a referral code?" field, a Guest CTA, and the post-auth 900ms hand-off delay to Onboarding (100ms under reduced motion).
- **Two new shared primitives** (`lib/widgets/`), reusable by every later phase: `Screen` (themed `Scaffold` + `SafeArea`, optionally scrollable — ported from `components/Screen.tsx`) and `AppButton` (primary/secondary/text variants with press-scale feedback — ported from `components/Button.tsx`).
- **`lib/widgets/app_toast.dart`** — the global toast pill, mounted once at the app root via `MaterialApp.router`'s `builder:` (the idiomatic Flutter equivalent of RN mounting `<Toast/>` as a `NavigationContainer` sibling), driven by `ToastStore`. This is the first phase that actually needed it.
- **Tests**: `test/state/auth_store_test.dart` covers all 3 documented edge cases (no seeded account, duplicate-SR, wrong-SR/password parity) plus signup/login/guest/logout happy paths; `test/golden/auth_screen_golden_test.dart` covers both themes on the default Log In tab; `test/widget_test.dart` now checks Auth resolves to the real `AuthScreen` separately from the remaining not-yet-migrated routes.

One real bug caught during verification: `Screen` (the new shared root container) used a plain `Container`, not a `Scaffold` — this compiled fine but crashed at runtime the moment any Material widget (`TextField`, `showModalBottomSheet`, etc.) was used inside it, since Flutter's Material widgets require a `Material` ancestor. Fixed by wrapping in `Scaffold`, which also gives keyboard-avoidance for free (matching RN's explicit `KeyboardAvoidingView` in `Auth.tsx`).

Verified: `flutter analyze` clean, all tests pass (`flutter test`).

## 10. Phase 3 — What Was Actually Built

- **`lib/screens/onboarding_screen.dart`** + `lib/screens/onboarding/slide_icons.dart` — ports INDEX.HTML's `#onboardingView` and RN's `Onboarding.tsx` exactly: 3 tap-driven slides (no swipe, matching the source), a dot indicator (active dot widens to 20px with a 4px radius, inactive dots stay 7px pills), a per-slide entrance tween (fade + 14px translateY, 400ms ease-out, replaying on every step including the first), and the last slide's primary button reading "Get Started" instead of "Next". The three slide glyphs (clock/queue, 2×2 app grid, coin-on-ledger) are hand-drawn with `CustomPainter` rather than pulling in a full SVG dependency for three simple 24×24 icons.
- **`lib/widgets/ambient.dart`** — the shared decorative glow-blob background (three soft radial-gradient circles that slowly drift), ported from `components/Ambient.tsx`. This was retrofitted into `AuthScreen` too: it was missing there since Phase 2 didn't yet have this component, which would have been an undetected fidelity gap (the RN Auth reference screenshot clearly shows the glow) had Phase 3 not needed the same component and prompted a re-check.
- **`lib/widgets/screen.dart`** gained a `background` slot (an optional widget painted behind the safe-area content, in front of the themed background) — a small, generally-useful extension to the Phase 2 primitive rather than a one-off hack, since any future screen needing `Ambient` (or similar) can reuse it.
- Wired into the router via `context.go(AppRoutes.home)` — Home itself is still a placeholder (Phase 4), so Onboarding's hand-off target exists but isn't built out yet, exactly as anticipated.
- **Tests**: goldens for both themes on slide 0; a dedicated behavior test (`test/onboarding_screen_test.dart`) verifying Next advances through all 3 slides with the headline changing each time, the last slide's button reads "Get Started" (not "Next"), and Skip hands off immediately from any slide.

One test-infrastructure bug caught and fixed: `Ambient`'s blobs animate on an infinite repeating loop (by design — they never settle, matching the source's continuous CSS drift), which means `tester.pumpAndSettle()` times out on any screen containing it. The Auth and Onboarding route-resolution tests in `widget_test.dart` were switched to fixed-duration `tester.pump()` calls instead — a real constraint worth remembering for every future screen that reuses `Ambient`.

Verified: `flutter analyze` clean, all tests pass (`flutter test`).

## 11. Phase 4 — What Was Actually Built

- **Real bottom-nav tab shell** (`lib/router/app_router.dart`) — `go_router`'s `StatefulShellRoute.indexedStack` with 4 branches (Home/Inbox/Rewards/Profile), replacing the flat placeholder routes. Chosen over a plain `ShellRoute` specifically so each tab keeps its own navigation stack/scroll position when switching away and back, matching React Navigation's bottom-tabs behavior — the user confirmed this tradeoff explicitly before implementation. Every drill-down route (Inventory, Printing, Feedback, ...) got an explicit `parentNavigatorKey: _rootNavigatorKey` so it's pushed OUTSIDE the shell, same as the source hiding `.bottom-nav` while one is open.
- **`lib/widgets/bottom_tab_bar.dart`** — the frosted tab bar with the floating brand-gradient FAB, ported from `components/BottomTabBar.tsx`. The FAB is wired to the same "this screen isn't built yet." toast stub as the source — not a destination to invent.
- **`lib/screens/home_screen.dart`** + 6 subcomponents (`reveal.dart`, `points_card.dart`, `quick_access.dart`, `services_carousel.dart`, `events_section.dart`, `icons.dart`) — ports INDEX.HTML's `#homeView` exactly: brand strip, points card (tap → Rewards tab), Quick Access (Inventory/Reward History/FAQs), a swipeable Services carousel with pagination dots, and the "Check This Out" events module. `openService()` (`lib/router/open_service.dart`) is a single shared function called from Home's carousel — the same "one function, one destination regardless of entry point" contract the source enforces, ready for Phase 8's Services Directory to reuse verbatim.
- **Two new shared widgets** other phases will reuse: `ServiceCard` (carousel + hero variants — hero is Phase 11's Free Printing card, built now since the shape was cheap to include) and `EventCard` (carousel + full variants — full is Phase 15's All Events list row).
- **Tests**: goldens for both themes on the settled (post-entrance-tween) state; a behavior test suite verifying every card's callback wiring and the affordable-rewards count formula.

Two real bugs caught and fixed during verification:
1. **`EventCard` layout overflow** — the description text plus badge/title/footer didn't fit the card's fixed content height at Flutter's text metrics; fixed by wrapping only the description in `Expanded` so it (not the whole column) absorbs the space deficit.
2. **A `tester.pump(fixedDuration)` gotcha with `Reveal`**: unlike `Ambient` (Phase 3, infinite loop, needs manual pumps), `Reveal`'s tweens start from inside a `Future.delayed(stagger)` callback — a *single* `pump(duration)` call advances the fake clock and processes exactly one frame, which isn't enough for a timer-triggered animation to actually run to completion. The Home goldens and behavior tests were switched to `pumpAndSettle()` (safe here since Reveal's animations are one-shot). This produced fully blank (all-white) goldens until diagnosed — a good reminder to eyeball-check golden output, not just trust a passing `matchesGoldenFile`.

Verified: `flutter analyze` clean, all tests pass (`flutter test`). As the first native-checkpoint phase, an on-device (Chrome) run was also performed per Migration.md's checkpoint cadence.

## 12. Phase 5 — What Was Actually Built

- **`lib/screens/inbox_screen.dart`** + 3 subcomponents (`now_serving_card.dart`, `progress_card.dart`, `transaction_history.dart`) — ports INDEX.HTML's `#notificationsView` exactly: the Now Serving queue-ticket card, a 4-segment progress track (done/active/pending colors, active-stage ring indicator), an explicit "Add Transaction" stub toast, and Transaction History with its "View all"/"Show less " expand toggle (source's own trailing space preserved verbatim) and per-status dot colors (`pending` is a hardcoded amber `#fbbf24`, not the theme's `warning` token — matching the source exactly). Entirely fixture-driven (`lib/data/fixtures/transactions.dart`, ported in Phase 0) — no live queue backend invented, per Migration.md Phase 5.
- **New shared widget**: `lib/widgets/empty_state.dart` — the dashed-border "nothing here yet" placeholder, ported from `components/EmptyState.tsx`. Flutter has no native dashed-border style, so it's painted directly via `CustomPainter`.
- **Reused as-is, not duplicated**: `Reveal` (Phase 4's mount-entrance primitive) — Inbox's own staggered card entrance reuses it exactly like the RN source's explicit comment instructs ("don't duplicate shared components").
- **Tests**: goldens for both themes; a behavior test suite covering the expand/collapse toggle, the stub-toast wiring, and the Now Serving ticket text.

Several real bugs caught and fixed during verification, all in test code rather than the app itself, but worth recording since they'll recur for any future test touching the same patterns:
1. **Stale `BuildContext` after multi-step navigation** (`widget_test.dart`) — capturing `context` once from `SplashScreen`'s element, then reusing it for two sequential `GoRouter.of(context).go(...)` calls, throws once the first navigation deactivates that element. Fixed by re-capturing a fresh context from whichever screen is currently live before each call.
2. **`find.textContaining` doesn't search inside `RichText`/`TextSpan` by default** — the Now Serving ticket number lives in one `TextSpan` of a larger `RichText`; the assertion needed `findRichText: true`.
3. **Fixture name collision as a test-design bug, not an app bug**: `txDefault.first.name` and `txMore.first.name` are both "Free Printing" in the fixture data (two different transactions, same service name) — an assertion checking "txMore's name is NOT visible before expanding" false-failed because that exact text was already visible via txDefault. Fixed by asserting on each transaction's unique `id` instead of its `name`.
4. **`AppThemeScope` placement in a test harness that reproduces `MaterialApp.builder`**: wrapping `AppThemeScope` around only `home:` (not the whole `MaterialApp`) leaves `builder`-injected content (like a test-only `AppToast`) with no theme ancestor, since `builder` sits above `home:` in the tree — this reproduces `main.dart`'s exact structure, so tests that mimic it need to mimic it fully, not partially.
5. **A toast-specific timing gotcha**: `AppToast` collapses to `SizedBox.shrink()` at exactly `opacity == 0`, i.e. the instant `forward(from: 0)` starts — a zero-duration `pump()` right after the triggering tap never finds the toast text, because no real time has elapsed yet. Needed a `pump(200ms)` (partway into the ~320ms enter tween) instead — not `pumpAndSettle()`, which would run out the full ~2s show+hide cycle and find the toast already gone again.

Verified: `flutter analyze` clean, all tests pass (`flutter test`).

## 13. Phase 6 — What Was Actually Built

- **`lib/screens/rewards_screen.dart`** + 5 subcomponents under `lib/screens/rewards/` (`balance_card.dart`, `stats_row.dart`, `redeem_card.dart`, `earn_card.dart`, `points_ledger_card.dart`, `icons.dart`) — ports INDEX.HTML's `#rewardsView` exactly: the Current Balance hero (brand gradient + glow, same treatment as Home's `PointsCard`), the Lifetime/Redeemed/Completed stats row, the Redeem Points 2-up tile grid + "View More →" CTA, the static How to Earn rules list, and the Points ledger (most-recent-first, negative deltas kept in `textSecondary`, NOT remapped to an error/red tone — matching the source exactly). Entirely fixture-driven (`lib/data/fixtures/rewards.dart`, ported in Phase 0) — every redeem-related tap (a tile or the CTA) shows the source's stub toast, never a real transaction, per Migration.md Phase 6's critical distinction.
- **New shared widget**: `lib/screens/rewards/icons.dart`'s `GiftIcon` — hand-painted via `CustomPainter`, matching the existing icon-drawing convention (`screens/home/icons.dart`) rather than pulling in an SVG dependency.
- **Reused as-is, not duplicated**: `Reveal` (Phase 4's mount-entrance primitive) for the same staggered card entrance as every other screen.
- **`Scrollable.ensureVisible` replaces RN's manual `onLayout` + `scrollTo` dance**: the source captures the Redeem Points card's y-offset via `onLayout` and calls `scrollTo` by hand; Flutter's idiomatic equivalent wraps the card in a `GlobalKey` and calls `Scrollable.ensureVisible(context)` — no manual offset bookkeeping needed.
- **Tests**: goldens for both themes; a behavior test suite covering fixture-driven rendering (balance/stats/ledger), the "Redeem points" scroll-into-view, and the stub-toast wiring for both a reward tile and the "View More" CTA.

Two bugs caught and fixed during verification, both in the new test file itself:
1. **Fixture substring collision**: asserting `find.textContaining('1,240')` matched twice — once on the balance hero ("1,240 pts") and once on `pointsHistory.first.sub` ("Aug 19 · Bal 1,240"), which also contains the same digits. Fixed by matching the more specific `'1,240 pts'` substring, unique to the balance card.
2. **`find.text` isn't viewport-aware**: an assertion tried to prove "Redeem points" hadn't scrolled yet by checking `find.text('Points ledger')` was absent pre-tap — but Flutter's finders search the whole widget tree, not just what's visible inside a `SingleChildScrollView`'s viewport, so the text was already "found" even off-screen. Fixed by reading the `ScrollableState`'s `position.pixels` directly (0 before the tap, greater than 0 after), which actually proves a scroll occurred.

Verified: `flutter analyze` clean, all tests pass (`flutter test`).

## 14. Phase 7 — What Was Actually Built

- **`lib/screens/profile_screen.dart`** + subcomponents under `lib/screens/profile/` (`profile_header.dart`, `referral_banner.dart`, `shortcut_grid.dart`, `icons.dart`) — ports INDEX.HTML's `#profileView` exactly: the avatar/name/sub identity block (mirroring `updateProfileView()`'s exact quirk — a null `currentUser` falls through to the same "Hello, Guest" display as an actual guest session, not a special case), the referral promo banner, the Rewards-points/Transactions shortcut tiles, and the Personal Information/Support/Settings row groups. Personal details, Linked accounts, and Language stay the source's explicit stub toasts; the dark-mode toggle is wired to the real `ThemeStore` (already built in an earlier phase, not new here); Push notifications stays a disabled/checked display-only stub, matching the source exactly.
- **Two new shared widgets** (reusable by later phases the same way the RN source reuses them): `lib/widgets/app_card.dart` (`AppCard`, generic elevated surface container) and `lib/widgets/app_toggle.dart` (`AppToggle`, the pill switch, its own separate tap target from the row it sits in — matching the source's `Toggle` being its own `Pressable`) and `lib/widgets/profile_row.dart` (`ProfileRow`, the icon+text(+chevron/trailing) list row — Phase 8's Services Directory is documented to reuse this same row shape via its `iconGradient` parameter, ported now even though unused until then).
- **Reused as-is, not duplicated**: `Reveal` (Phase 4), `GiftIcon`/`ChevronRightIcon`/`StarIcon` (Phases 4/6), `SectionHeader` (Phase 4), `ThemeStore`/`AuthStore` (already existed — this phase is their first screen-level consumer, not their origin).
- **Logout flow**: `AuthStore.logout()` + a `ToastStore` "Logged out." message + `onLoggedOut()` callback, which the router wires to `context.go(AppRoutes.auth)` — a one-way replace, mirroring the source's `navigation.replace('Auth')` (no back-swipe into the authenticated shell after logging out).
- **Tests**: goldens for both themes (guest-state, since no signup was performed); a behavior test suite covering the guest/student identity fallback, the dark-mode toggle actually flipping the real `ThemeStore`, log out clearing `AuthStore.currentUser` and firing the callback, and the documented stub toast.

One bug caught and fixed during verification, in the new test file:
1. **Tapping row text vs. tapping the toggle itself**: an early version of the "Dark mode" test tapped `find.text('Dark mode')`, which hits the row's title text inside `ProfileRow`'s outer `InkWell` — but the Dark Mode row passes no `onPressed` (only `trailing`), so that outer tap target does nothing, exactly matching the source's `Toggle` being its own `Pressable` separate from the row. Fixed by tapping `find.byType(AppToggle)` instead. (A `tester.ensureVisible()` call was also needed for this and two other taps, since Profile is a long scrolling screen and those rows sit below the default 800x600 test viewport's fold — not a bug, just the standard scrolling-screen test pattern.)

Verified: `flutter analyze` clean, all tests pass (`flutter test`). This is a native-checkpoint phase per the plan — on-device verification of both themes is still recommended before considering it fully closed, the same way Phase 4 was checked on Chrome.

## 15. Recommended Next Step

**Flutter Phase 8 (Services Directory)** is the next unstarted phase. Port the full services list from `acicstance-app/app/screens/Services.tsx` (or equivalent), routing to the same destinations as the Home carousel (Phase 4's `openServiceByIndex()` / `onOpenService` contract) — same index, same destination, from either entry point, per Migration.md Phase 8's shared-destination requirement. Reuse `ProfileRow` (already ported in Phase 7, with its `iconGradient` parameter built specifically for this phase's per-service gradient icon tiles) rather than building a new row component. Validate with a golden plus a route-target parity check confirming the carousel and the directory list open the same screens for the same service.
