> **Status:** Phase 0 (Foundation), Phase 1 (Splash), Phase 2 (Authentication), Phase 3 (Onboarding), Phase 4 (Home Shell), Phase 5 (Inbox), Phase 6 (Rewards), Phase 7 (Profile, Settings, Theme, Feedback Entry), Phase 8 (Services Directory), Phase 9 (Inventory Root), Phase 10 (Inventory Category & Item Detail), Phase 11 (Free Printing), Phase 12 (School Supplies), Phase 13 (Hygiene Essentials & Reviewer Hub), Phase 14 (Academic Contest & DRRM), Phase 15 (FAQs & Events), and Phase 16 (Feedback, Referral & Full Regression) are implemented in `acicstance_flutter/`. `flutter analyze` is clean and all 193 tests pass. Every phase in this plan is now implemented — the migration's on-screen scope is complete; only Phase 10's and Phase 16's own on-device native-checkpoint passes remain outstanding (see §23/§24).
>
> **Post-migration note:** `acicstance-app/` (the RN/Expo source referenced throughout this document as the "behavioral/architectural authority") has been removed from the repository now that the Flutter migration is complete — its full history remains recoverable via `git log --all -- acicstance-app/`. The document's citations of specific `acicstance-app/...` files below are left as-is; they're an accurate historical record of how each phase was ported, they just can't be "clicked through" in the current working tree anymore. The visual-regression reference screenshots it held were copied to `acicstance_flutter/testing/references/` beforehand — see `acicstance_flutter/testing/README.md`.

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

**Phase 8 — Services Directory** ✅ *Implemented* — Goal: full services list routing to same destinations as the Home carousel. Files: `screens/services/`. Validation: golden + route-target parity check vs. carousel. Exit: identical destinations both entry points.

**Phase 9 — Inventory Root** ✅ *Implemented* — Goal: category list, status states (available/limited/unavailable/etc.). Files: `screens/inventory/`. Validation: golden per status state. Exit: status pill colors match `statusColors` tokens.

**Phase 10 — Inventory Category & Item Detail (native checkpoint)** ✅ *Implemented* — Goal: category/item detail + action verbs (Borrow/Request/Reserve/Join Queue/Notify Me/Request Support); generic `Access` stays a stub ("not built"). Files: `screens/inventory/category_detail`, `item_detail`. Validation: golden + on-device; confirm stub not expanded. Exit: parity with RN action set exactly.

**Phase 11 — Free Printing** ✅ *Implemented* — Goal: file picker, settings, local price/points calc, simulated submit. Files: `screens/printing/`. Validation: golden + calc unit tests matching RN's pricing logic. Exit: same formula, same simulated (non-network) submit.

**Phase 12 — School Supplies** ✅ *Implemented* — Goal: granting vs. borrowing modes, cart flow. Files: `screens/school_supplies/`. Validation: golden both modes + cart behavior tests. Exit: cart math matches RN fixtures.

**Phase 13 — Hygiene Essentials & Reviewer Hub** ✅ *Implemented* — Goal: shared resource-request component system; Reviewer Hub's physical vs. digital verbs. Files: `screens/hygiene/`, `screens/reviewer_hub/`, shared `widgets/resource_request/`. Validation: golden both screens. Exit: shared component reused, not duplicated.

**Phase 14 — Academic Contest & DRRM** ✅ *Implemented* — Goal: Academic Contest stays informational-only (no cart); DRRM quick actions stay explicit "not built" stubs. Files: `screens/academic_contest/`, `screens/drrm/`. Validation: golden; confirm no new screens invented for DRRM actions. Exit: stub parity confirmed.

**Phase 15 — FAQs & Events** ✅ *Implemented* — Goal: FAQ accordion; Events List/Detail with dual entry-point return behavior (`fromList` param). Files: `screens/faqs/`, `screens/events/`. Validation: golden + navigation test for both entry points' back-targets. Exit: back-navigation matches `fromList`/`fromHome` RN semantics.

**Phase 16 — Feedback, Referral & Full Regression (final native checkpoint)** ✅ *Implemented* — Goal: feedback form, referral banner, full-app visual + behavioral regression across all screens/themes. Files: `screens/feedback/`, full `testing/` run. Validation: full golden suite + on-device pass. Exit: Flutter app at parity with RN Phase 16 scope; no unimplemented phase gaps.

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

## 15. Phase 8 — What Was Actually Built

- **`lib/screens/services_directory_screen.dart`** — ports INDEX.HTML's `#servicesDirectoryView` exactly: a Back button + "All Services" header, then a plain, full, scrollable list of every service (deliberately not another carousel, matching the source's own comment). Each row is the same `services` fixture Home's carousel already reads (same icon, name, description), via acicstance-app's `app/screens/ServicesDirectory.tsx`.
- **Two new shared widgets, needed for every drill-down screen from here on**: `lib/widgets/icon_button.dart` (`AppIconButton`, the small circular/square icon-only button repeated across every drill-down header) and `lib/widgets/back_button.dart` (`AppBackButton`, the chevron-left circular back button built on top of it) — ported now because Services Directory is the first drill-down screen to need one; every later drill-down phase reuses these rather than re-inventing a back button.
- **Zero duplicated routing logic**: every row resolves through the exact same `openService()` helper (`lib/router/open_service.dart`, already extracted during Phase 4/6) that Home's carousel calls — Migration.md Phase 8's critical requirement that a service opened from either entry point reaches the same destination is satisfied by construction, not by keeping two copies in sync.
- **Reused as-is, not duplicated**: `ProfileRow` (Phase 7, via its `iconGradient` parameter — built in Phase 7 specifically for this phase's per-service gradient icon tiles) and `serviceIcon()` (Phase 4's icon-lookup function).
- **Tests**: goldens for both themes; a behavior test suite covering every service's name/description rendering, the Back button popping back to Home, a routed service (Free Printing) reaching the same `PlaceholderScreen` destination the carousel would, and the one unrouted service (tutoring) showing its documented stub toast rather than a real destination.

Two bugs caught and fixed during verification, both in the new test file (the same two categories of mistake Phases 5/6 already found once each — worth naming explicitly since they're clearly a recurring pattern in this test-writing style, not one-off mistakes):
1. **Stale `BuildContext` after multi-step navigation** (again) — `tester.element(find.byType(SplashScreen))` was reused for a second `.push()` call after already navigating away from Splash to Home. Same fix as Phase 5: re-capture a fresh context from `HomeScreen` (the currently-live screen) before the second navigation.
2. **`find.text` isn't viewport- or stack-aware** (again) — an assertion tried to prove tapping "Free Printing" navigated away by checking `find.text('Free Printing')` was absent afterward. But `context.push` keeps the previous route in the widget tree (just not visible, to support back-navigation), so the text was still "found" underneath the new `PlaceholderScreen`. Fixed by asserting the destination directly (`find.widgetWithText(PlaceholderScreen, 'Free Printing')`) instead of trying to prove a negative about the old screen.

On-device verification for this phase (and the Phase 7 native checkpoint, run together): the app was launched on a physical Android device (`flutter run` targeting a connected phone over USB) and confirmed working. The first attempt stalled for an extended period because the Android SDK's Platform 35 component wasn't yet installed and Gradle's own download progress wasn't visible in the log; installing it directly via `sdkmanager "platforms;android-35"` (which does show progress) resolved it, and the subsequent `flutter run` built and launched successfully.

Verified: `flutter analyze` clean, all tests pass (`flutter test`).

## 16. Phase 9 — What Was Actually Built

- **`lib/screens/inventory_screen.dart`** — ports INDEX.HTML's `#inventoryView` exactly: Back button + "Inventory" header, intro copy, the blue-tinted "availability changes" info banner, the full category list (every entry in `inventoryCategories`, unchanged since Phase 0 — nothing invented), and the italic prototype disclaimer note. Every row renders identically regardless of `kind` (that distinction only drives Phase 10's Category Detail layout) — this phase only needed each row's `status` to render via the new shared `StatusPill`.
- **New shared widget**: `lib/widgets/status_pill.dart` (`StatusPill`) — the dot+label availability pill, reading colors off the `StatusColors` tokens already in `lib/theme/palette.dart` (ported in Phase 0). Kept deliberately separate from Transaction History's own `_statusColor`/dot-row (Phase 5) — the source itself keeps `.inv-status` and `.tx-status` as two different components with different data shapes (`StatusPillData`/`StatusType` vs. `RequestStatus`), so this port doesn't force a shared abstraction the source doesn't have either.
- **`lib/screens/inventory/icons.dart`** — the full `INV_ICON` set (14 glyphs: wifi/printer/droplet/archive/pencil/gift/book/layers/cap/trophy/sim/shield/heart, plus `chat` reusing Phase 7's `ChatIcon` — the exact same path in the source, not a coincidental match) and `InfoIcon`, kept as its own self-contained namespace exactly like the source, even where a couple of shapes (printer/droplet/pencil/trophy) are visually close to some service icons — the source authors these as independent glyphs, not shared ones, so this port doesn't collapse them either.
- **Routing split, mirroring the source's `openCategory()` switch exactly**: four categories (`hygiene-granting`, `reviewer`, `contest`, `drrm`) route straight to their own existing service screens with `fromHome: false` in the query string (their OWN back button returns to Inventory, not Home — the opposite direction of the same param `open_service.dart` documented in Phase 8); every other category opens the still-Phase-10-placeholder `CategoryDetail` route with its own `categoryId`.
- **Reused as-is, not duplicated**: `AppBackButton`/`AppIconButton` (Phase 8) and `ChevronRightIcon` (Phase 4).
- **Tests**: goldens for both themes; a behavior test suite covering every category's name rendering (with a documented note that several categories legitimately share the exact same status label text, e.g. "AVAILABLE" on 5 categories — not asserted unique), the Back button popping to Home, a generic category reaching Category Detail with its own id, and each of the four special categories reaching their own service screen instead.

One bug caught and fixed during verification — the same recurring pattern Phases 7/8 already found: **rows below the default 800×600 test viewport's fold aren't tappable without scrolling first**. The four special-category tests (`hygiene-granting`/`reviewer`/`contest`/`drrm`, all near the bottom of a 13-category list) failed with a hit-test warning until each tap was preceded by `tester.ensureVisible()`.

On-device note: this phase did not require a fresh native build — the Phase 7/8 on-device verification (`flutter run` on the connected Android phone) already confirmed the toolchain and app work end-to-end; Phase 9 was verified via `flutter analyze`/`flutter test` plus visual golden inspection.

Verified: `flutter analyze` clean, all tests pass (`flutter test`).

## 17. Phase 10 — What Was Actually Built

- **`lib/screens/category_detail_screen.dart`** — ports INDEX.HTML's `openCategoryDetail()` exactly: category blurb, an optional "community-donated" tag, then a body that branches on `kind` precisely like the source (`items` → item-card list; `application` → Summary Card only, no list; `slots` → Summary Card plus optional "Materials on hand" and "Choose a subject" sections; `links` → a plain action-row list), ending in the shared prototype disclaimer. Reachable for ANY category id, including the 4 special-cased ones Phase 9 routes elsewhere — this screen itself doesn't special-case them either, matching the source's own separation of concerns (the special-casing lives entirely in Phase 9's list-row tap handler, one level up).
- **`lib/screens/item_detail_screen.dart`** — ports `openItemDetail()` exactly: status pill, info text, a conditional key/value detail list (Status always shown; Quantity/Slots, Current queue, and Next availability each independently conditional on the field being present — unlike Category Detail's item-card "next line," which only shows one of `next`/`queue`), an "unavailable" banner whose copy depends on whether the owning category is a service (`slots`/`application`) or physical stock, and the action CTA. Looked up by `{categoryId, itemName}` (route params must be serializable) rather than passed the whole object — resolves against `items`/`materials`/`slots`, or synthesizes an item from `summary` when `itemName` matches `summary.title` (mirrors the source's `Object.assign({name:summary.title,...}, summary)`).
- **5 new shared widgets** under `lib/screens/inventory/`: `DetailList` (the key/value row card), `InvItemCard` (one row per item/material/slot), `LinkRow` (the Feedback & Referral row shape, always the chat icon regardless of link — matching the source's hardcoded template), `ProtoNote` (the italic disclaimer, now shared instead of duplicated inline as Phase 9's own copy was), and `SummaryCard` (the single big CTA card `slots`/`application` categories show).
- **`InventoryActionLabel` extension** on `InventoryAction` (`lib/models/inventory.dart`) — the source's action type is a plain string union used directly as both the button label and the message-map lookup key; this getter ports that same literal string 1:1, and `lib/screens/inventory/actions.dart` ports `invPerformAction()`'s full message map verbatim (every action still just shows a prototype toast — Borrow/Request/Reserve/the three fixed-copy Reserve-X-Slot variants/Join Queue/Notify Me/Request Support/Access — never a real transaction, queue, reservation, or notification).
- **Reused as-is, not duplicated**: `AppBackButton` (Phase 8), `StatusPill` (Phase 9), `InfoIcon`/`InvHeartIcon` (Phase 9).
- **Tests**: goldens covering all 4 `kind` branches plus the donated-tag variant (Category Detail) and both an available and an unavailable item (Item Detail); a behavior suite covering item-list rendering and navigation, the Summary Card's synthesized-item navigation, the links list's Feedback routing vs. stub toast, the donated tag, every detail-list row's conditional presence, both unavailable-note copy variants, and 3 representative action-message checks (a per-item message, a fixed-copy message, and the `Access` stub).

Two bugs caught and fixed during verification:
1. **A real app bug, not just a test bug**: `DetailList`'s key/value `Row` had no width constraint on the value `Text`, so a long value overflowed the row — visible when Item Detail is opened via a Summary-synthesized item, whose `sub` can be a full sentence (e.g. "Limited assistance available for registration fees, materials, and coaching sessions.") rather than a short "4 of 6"-style answer the source's own short values never stress-test. Fixed by wrapping the value in `Flexible` with right-alignment, so it wraps instead of overflowing.
2. **Stale test assumption**: `inventory_screen_test.dart` (written in Phase 9, before Category Detail existed) still asserted tapping a generic category reached a `PlaceholderScreen` titled "Category Detail (wifi)" — true in Phase 9, false now that Phase 10 replaced that placeholder with the real screen. Fixed by asserting `CategoryDetailScreen` instead (its own thorough coverage lives in this phase's `category_detail_screen_test.dart`).

On-device verification: attempted via `flutter run -d be387ebf` on the same connected Android phone the Phase 7/8 checkpoint already confirmed working, but the install failed this time (`INSTALL_FAILED_INSUFFICIENT_STORAGE`, then a retry hit an on-device install-permission prompt that timed out unanswered) — a device-storage/permission issue, not a code issue. **Still pending**: free up storage on the phone and re-run `flutter run -d be387ebf`, confirming the install prompt if one appears, to close out this phase's native-checkpoint requirement with a fresh confirmation.

Verified: `flutter analyze` clean, all tests pass (`flutter test`).

## 18. Phase 11 — What Was Actually Built

- **`lib/screens/printing_screen.dart`** — ports INDEX.HTML's `#printingView` end to end: the photo hero (`ServiceCard` in `hero` variant, reused verbatim from Phase 10's — actually Phase 8's — component, still the documented missing-photo gradient fallback since Free Printing's photo is an unextractable base64 data URI), local file selection, the print settings editor, the live-updating total, and submit. Front-end only throughout: file selection, price/points math, and "sending to print" are all local/simulated — there is no backend printing service (Migration.md Phase 11's explicit rule).
- **`updatePrintTotal()` ported verbatim** as inline arithmetic in `_PrintingScreenState.build()`: `unit = max(0.5, paperTypes[paperIdx].rate + qualities[qualityIdx].add + colorTypes[colorIdx].add)`, `total = unit * copies`, `points = round(total * 10)` — same floor, same rounding, same source values (`lib/data/fixtures/printing.dart`, already ported in Phase 0).
- **6 new widgets** under `lib/screens/printing/`: `UploadButton` (tap opens `file_picker`, this phase's one new dependency — a stock, local-only file picker, not a custom upload pipeline), `PrintSettingsCard` (the compact summary ⇄ full editor toggle, using `AnimatedSize` rather than RN's manually-measured `Animated.View` height — the idiomatic Flutter equivalent of the same "two mutually-exclusive states, pencil toggles either way, Save Settings only ever closes" behavior), `TileGrid`/`OptionTile` (the 2-up selectable option grid, row-chunked since Flutter has no CSS Grid — same pattern Rewards' redeem grid already established in Phase 6), `PaperPreview` (the dog-eared paper-size card, its vertical label rotated via `RotatedBox` instead of RN's `writing-mode:vertical-rl`), and `PrintTotalCard` (the gradient price/points summary).
- **New shared widget**: `lib/widgets/stepper.dart` (`AppStepper`) — the +/− quantity control, built as a genuinely shared primitive from the start per the source's own comment that School Supplies/Hygiene (Phases 12–13) reuse the identical component for per-item quantity, not printing-specific.
- **`PrintState`** (`lib/screens/printing/print_settings_card.dart`) — an immutable `copyWith`-based snapshot of the 7-field editor state (paper/color/quality/arrangement/pages/customPages/copies), replacing RN's `useState` + spread-merge `updateState()`, owned by `PrintingScreen` and passed down.
- **Reused as-is, not duplicated**: `ServiceCard` hero variant (Phase 8), `AppBackButton`, `AppButton`, `AppCard`, `AppIconButton`, `Screen`, `serviceIcon('printing')` (Phase 4's home icon set).
- **Tests**: goldens for the collapsed-summary state (light + dark) and the expanded-editor state (light); a behavior suite covering the default price/points calculation, the fixture's cheapest-combination arithmetic (confirms the raw formula, not just the floor clamp — no combination in the current fixture data actually drops below the ₱0.50 floor), total scaling via the Stepper, the no-file-selected error toast blocking submission without navigating back, the summary/editor toggle, and the custom-pages text field appearing only for the "Custom Pages" option.

Two bugs caught and fixed during verification:
1. **A real app bug, not just a test bug**: `AppStepper`'s +/− buttons wrapped a `Semantics(label: ...)` directly around a `Text('+'/'−')` child. The descendant `Text` contributes its own glyph as semantics content, which merges with (and in practice supersedes, for both assistive-tech and `find.bySemanticsLabel` purposes) the intended `'Increase quantity'`/`'Decrease quantity'` label — so a screen reader would have announced "+" instead of the actual affordance. Fixed by wrapping the `Text` in `ExcludeSemantics`, matching how `AppIconButton` avoids the same problem by using icon children (which don't inject their own semantics text) instead of text glyphs.
2. **Stale test assumption**: `services_directory_screen_test.dart`'s "tapping a routed service reaches the same destination as the Home carousel" test (written when Free Printing was still a `PlaceholderScreen`) asserted that placeholder's title text. Fixed by asserting `PrintingScreen` instead, same pattern as Phase 10's `inventory_screen_test.dart` fix.

On-device note: this phase did not require a fresh native build — no new on-device checkpoint is scheduled until Phase 16 (per the RN plan's checkpoint cadence, phases 4/7/10/16). Phase 10's on-device recheck (deferred for a phone-storage issue) remains separately outstanding and is unrelated to this phase's scope.

Verified: `flutter analyze` clean, all 110 tests pass (`flutter test`).

## 19. Phase 12 — What Was Actually Built

- **`lib/screens/school_supplies_screen.dart`** — ports INDEX.HTML's `#schoolSuppliesView` end to end: the Granting/Borrowing mode toggle, the per-mode browsable item list (`ssGrantingItems`/`ssBorrowingItems`, ported in Phase 0) with its quantity stepper and Add Item button, and the persistent Selected Items cart with per-item quantity editing, Remove, "+ Add another item", and Continue. `ssGetQty`/`ssChangeBrowseQty`/`ssAddItem`/`ssChangeCartQty`/`ssRemoveItem` are ported as plain `setState` updates instead of DOM re-renders, but the same rules apply: quantity is chosen before adding, capped at `avail`, frozen once out of stock or already added, and Continue clears only the CURRENT mode's cart while leaving the other mode's untouched. Back always returns Home (not conditional on entry point, unlike Hygiene/Reviewer Hub's `fromHome` — those are later phases).
- **`_ModeState`** (private to the screen) — an immutable `{qty, added}` pair per mode, replacing RN's `{granting:{}, borrowing:{}}` two-key state object; `Map<SchoolSuppliesMode, _ModeState> _byMode` keeps the two modes' carts genuinely independent, verified explicitly by a dedicated test (adding in Granting, switching to Borrowing, switching back — Granting's pick survives untouched).
- **4 new widgets** under `lib/screens/school_supplies/`: `ModeCard` (the Granting/Borrowing selector, its selected-state gradient wash reproduced as a literal theme-independent color pair exactly like the source, not mapped to a token), `SupplyItemRow` (icon/name/status/stepper/Add-Item, with the stepper's `min`/`max` pinned to the current quantity once locked — the same bounds-freezing trick `AppStepper`'s own disabling already handles), `SelectedItemsCard` (empty-state dashed-border note vs. the populated cart card — always rendered, never conditionally unmounted, matching the source's "persistent" comment), and `icons.dart` (`ssIcon()`, the 15-key lookup table this phase's fixtures actually use, plus `BorrowBoxIcon` for the Borrowing mode card).
- **Reused as-is, not duplicated**: `AppBackButton`, `AppButton`, `AppCard` (Phase 8), `AppStepper` (built in Phase 11 anticipating this reuse, per the source's own comment).
- **Tests**: goldens for the empty-cart state (light + dark) and a one-item-added state (light); a 10-case behavior suite covering the mode default and switch, both out-of-stock items showing "Unavailable" with a frozen stepper, the low-stock label threshold, adding/removing an item, the two-mode cart independence, both modes' distinct Continue toast copy, and the Back button.

No bugs found this phase — `AppStepper`'s Phase 11 accessibility fix (`ExcludeSemantics`) and the established `ensureVisible`-before-tap test discipline both carried over cleanly with no new issues. Two test-only fixes were needed during verification, both my own test-authoring mistakes rather than app bugs: an assertion that assumed only one `avail:0` item existed in `ssGrantingItems` (there are two — Folder and Correction Tape), and a "Remove" button tap that needed `ensureVisible` first (below the default 800×600 test viewport's fold, the same recurring lesson from every prior phase's list-heavy screen).

On-device note: this phase did not require a fresh native build — no new on-device checkpoint is scheduled until Phase 16 (per the RN plan's checkpoint cadence, phases 4/7/10/16).

Verified: `flutter analyze` clean, all 124 tests pass (`flutter test`).

## 20. Phase 13 — What Was Actually Built

- **`lib/screens/hygiene_screen.dart`** — ports INDEX.HTML's `#hygieneGrantingView`: a single flat item list (no Granting/Borrowing tabs, unlike School Supplies) with the same Add Item → ✓ Added → cart → Continue flow, via the shared resource-request system this phase builds. Header shows "Hygiene Essentials Granting"; back button's semantic label is the static "Back to Inventory" regardless of `fromHome`, matching the source's literal, non-dynamic label exactly.
- **`lib/screens/reviewer_hub_screen.dart`** — ports `#reviewerHubView`: the same shared list+cart shape, but each item carries its own action verb (`ResourceItem.action`/`addedLabel`) — 'Borrow'/'✓ Borrowed' for the 5 physical materials, 'Receive'/'✓ Received' for the one digital item (Recorded Lecture Access Codes / Links). Continue's toast wording is deliberately distinct from Hygiene/School Supplies ("resource type(s)" / "the CICS help desk will process this shortly" vs. "item type(s)" / "pick up at the CICS help desk") — preserved verbatim, not unified, since the source itself keeps them separate. Back button's semantic label is the plain, static "Back" (no destination noun), also preserved exactly.
- **Shared `lib/screens/resource_request/` system** (this phase's core deliverable, per Migration.md's "why combined" rationale): `ResourceRequestController` (a `ChangeNotifier` port of `useResourceRequestList()` — get/change/add/remove/reset, generalizing Phase 12's per-mode state into one reusable owner both screens instantiate independently), `ResourceItemRow` (School Supplies' `SupplyItemRow` generalized with per-item action verb/added-label, defaulting to 'Add Item'/'✓ Added' when a fixture doesn't set them), `ResourceCart` (School Supplies' `SelectedItemsCard` generalized to take an explicit `continueLabel` instead of deriving one from a mode, since neither screen has Granting/Borrowing tabs), and `icons.dart` (`resourceIcon()`, the 12-key lookup table this phase's fixtures use — `droplet` intentionally redefined locally rather than cross-imported from School Supplies' copy, matching that phase's own self-contained-icon-file precedent).
- **`fromHome`/back-navigation**: the router parses `state.uri.queryParameters['fromHome']` and passes two callbacks — `onBack` (`Navigator.pop()`, used when `fromHome` is false, i.e. reached via Inventory) and `onBackToHome` (`context.go(AppRoutes.home)`, used when `fromHome` is true, i.e. reached via Home/Services Directory). `context.go()` clears the whole go_router stack and lands on Home unconditionally — the idiomatic Flutter equivalent of the source's `navigation.popToTop()`, reproducing its "always land on Home regardless of stack depth" semantics without needing to replicate RN's imperative stack-popping.
- **Reused as-is, not duplicated**: `AppBackButton`, `AppCard`, `AppButton` (Phase 8), `AppStepper` (Phase 11).
- **Tests**: goldens for both screens' empty-cart state (light + dark) and a one-item-added state (light) each; two 6–7-case behavior suites covering item listing, out-of-stock/low-stock display, add/remove, Continue's exact toast wording per screen, and both `fromHome` branches routing to the correct callback. Two stale Phase-9-era assertions in `inventory_screen_test.dart` (asserting the old `PlaceholderScreen` titles for the `hygiene-granting`/`reviewer` special-cased categories) were updated to assert the real screen types instead, and `widget_test.dart`'s router smoke test gained dedicated Hygiene/Reviewer Hub route checks, same pattern as every prior phase's placeholder-replacement cleanup.

No app bugs found this phase — the shared `ResourceRequestController`/`ResourceItemRow`/`ResourceCart` system is structurally proven by School Supplies' Phase 12 precedent, and no new widget patterns were introduced that could hit a fresh accessibility or layout issue. All tests passed on the first full run after the stale-placeholder test fixes.

On-device note: this phase did not require a fresh native build — no new on-device checkpoint is scheduled until Phase 16 (per the RN plan's checkpoint cadence, phases 4/7/10/16).

Verified: `flutter analyze` clean, all 145 tests pass (`flutter test`).

## 21. Phase 14 — What Was Actually Built

- **`lib/screens/academic_contest_screen.dart`** — ports INDEX.HTML's `#academicContestView`: a static, non-stateful `acsItems` list (no quantity, no cart, no "added" concept anywhere on this screen — Migration.md's "explicitly out of scope for this first pass," verified by a dedicated test confirming none of Phase 12/13's item-selection affordances leaked in), a promo callout, and ONE request action that always fires the same fixed success toast regardless of which items exist. Deliberately does NOT reuse Phase 13's `ResourceRequestController`/`ResourceItemRow`/`ResourceCart` — this screen has no per-item state or cart at all, so forcing that reuse would have meant retrofitting stateful machinery onto a screen that structurally doesn't need it.
- **`lib/screens/drrm_screen.dart`** — ports `#drrmView`: "action-first" layout (emergency button and immediate-assistance notice above everything else, Quick Actions next, the resource grid last), via `EmergencyButton` (a one-off red CTA, not built on `AppButton` since no other screen needs an emergency variant), `QuickActionGrid` (a fresh 3-column tile grid — deliberately not retrofitted onto Home's `QuickAccess`, which is hardcoded to Home's own fixed 3 items, same "don't force reuse" precedent as Phase 11's `TileGrid` staying local), and `ResourceChipGrid` (a 2-column, non-interactive reference grid — the source never attaches a tap handler to these chips, confirmed by a dedicated test that no stub toast fires from merely rendering it). The emergency button and all 3 Quick Actions are explicit prototype stubs (toast-only, "this screen isn't built yet") — Migration.md's stub-preservation rule verified by not inventing any destination screens for them.
- **2 new icon sets**: `lib/screens/academic_contest/icons.dart` (6 keys: ticket/bus/printer/mug/shirt/megaphone) and `lib/screens/drrm/icons.dart` (12 keys: archive/mapicon/phone/medkit/flashlight/whistle/examdoc/blanket/plug/bottle/tape/pill — `archive` and `mapicon` each reused across both Quick Actions and the resource grid via one lookup table), both scoped to their own screen's fixtures only, matching every prior phase's incremental icon-file precedent.
- **`fromHome`/back-navigation**: both screens reuse Phase 13's exact `fromHome` query-param + `onBack`/`onBackToHome` (`context.go(AppRoutes.home)`) pattern verbatim — no new navigation mechanism needed.
- **Reused as-is, not duplicated**: `AppBackButton`, `AppButton`, `AppCard`-equivalent surface styling (Phase 8), theme's `emergencyGlow` shadow preset (Phase 0, first real consumer).
- **Tests**: goldens for both screens (light + dark, no secondary state needed since neither screen has an expand/collapse or cart-populated variant); two 5–7-case behavior suites covering full item/action listing, the DRRM stub-toast wording per quick-action and the emergency button, confirmation that resource chips are genuinely non-interactive, and both `fromHome` branches for each screen. Two stale Phase-9-era placeholder assertions in `inventory_screen_test.dart` (for the `contest`/`drrm` special-cased categories) were updated to the real screen types, and `widget_test.dart` gained dedicated Academic Contest/DRRM route checks — same recurring placeholder-replacement cleanup as every prior phase.

One test bug caught and fixed during verification (not an app bug): `academic_contest_screen_test.dart` asserted `find.text(item.name)` `findsOneWidget` for every `acsItems` entry, but the last item's name, "Competitor Promotion & Recognition," is also the promo callout's own title below the list — the same string legitimately rendering twice. Fixed by relaxing to `findsWidgets`, same pattern as Phase 10's "Academic Contest Support" category-header/summary-title overlap.

On-device note: this phase did not require a fresh native build — no new on-device checkpoint is scheduled until Phase 16 (per the RN plan's checkpoint cadence, phases 4/7/10/16).

Verified: `flutter analyze` clean, all 164 tests pass (`flutter test`).

## 22. Phase 15 — What Was Actually Built

- **`lib/screens/faqs_screen.dart`** — ports INDEX.HTML's `#faqsView`: the intro line and the independent accordion list (`faqs`, ported in Phase 0) — each row opens/closes entirely on its own, verified by a dedicated test confirming opening one FAQ never closes an already-open sibling (no single-open-at-a-time behavior, unlike a typical accordion). Single entry point (Home's Quick Access "FAQs" tile only), so the back button always calls `context.go(AppRoutes.home)` — no `fromHome` branch needed here, same simplification Events List below also gets.
- **`lib/screens/faqs/faq_item.dart`** (`FaqItem`) — an independent accordion row using `AnimatedSize` + `AnimatedRotation` for the expand/chevron-rotate, the same idiomatic-Flutter equivalent of RN's measured-height Reanimated technique this migration already used for `PrintSettingsCard` (Phase 11).
- **`lib/screens/events_list_screen.dart`** — ports `#eventsListView`: the full-width event list, reusing `EventCard`'s `full` variant verbatim — that variant was already built in Phase 4 anticipating this reuse, so no new card code was needed at all, only the screen shell around it. Single entry point (Home's "Check This Out" → "View More" only), same `context.go(AppRoutes.home)` back-button simplification as FAQs.
- **`lib/screens/event_detail_screen.dart`** — ports `#eventDetailView`/`openEventDetail()`: badge, description, a Date/Time/Location detail-row card, and the source's own prototype disclaimer. The dynamic title (`event.name`) is the one drill-down screen in this migration whose header isn't static text. **The `fromList` back-navigation split is this phase's core new mechanism** — genuinely two different destinations depending on entry point, not a fixed boolean like Phase 13/14's `fromHome`: `fromList: true` (opened from the All Events list) pops back to that list; `fromList: false` (opened directly from Home's "Check This Out" row) clears the whole stack via `context.go(AppRoutes.home)`. Verified by two dedicated tests, each confirming the OTHER callback is never invoked, not just that the expected one fires.
- **Router**: `AppRoutes.eventDetail`'s builder resolves `eventId` against the shared `events` fixture (mirroring the source's `if (!event) return null;` — returns `SizedBox.shrink()` on a miss, same pattern as Phase 10's Category/Item Detail lookups) and reads `fromList` from the query string, passing two distinct callbacks (`onBackToList`/`onBackToHome`) rather than one generic "back" — the screen itself never has to know which navigation primitive each target needs.
- **Reused as-is, not duplicated**: `AppBackButton`, `EventCard` (both variants, Phase 4), `Screen`.
- **Tests**: goldens for all 3 screens (FAQs collapsed light+dark and one-row-expanded light; Events List light+dark; Event Detail light+dark); three behavior suites (5/3/4 cases) covering full FAQ listing with independent-accordion verification, event listing and card-tap callback identity, and — the phase's real complexity — both `fromList` branches for Event Detail, each proving the wrong callback stays uncalled.

No bugs found this phase — reusing Phase 4's `EventCard.full` variant and Phase 13/14's `context.go`-for-Home pattern meant no new mechanism had to be invented except the `fromList` dual-callback split, which tested clean on the first full run.

On-device note: this phase did not require a fresh native build — no new on-device checkpoint is scheduled until Phase 16 (per the RN plan's checkpoint cadence, phases 4/7/10/16).

Verified: `flutter analyze` clean, all 186 tests pass (`flutter test`).

## 23. Phase 16 — What Was Actually Built

- **`lib/screens/feedback_screen.dart`** (`FeedbackScreen`) — ports INDEX.HTML's `#feedbackView` (~line 1284) directly, not from RN: acicstance-app's own `app/screens/Feedback.tsx` never got past a Phase-16-placeholder (`<PlaceholderScreen title="Feedback & Referral" .../>`), so this is the one screen in the whole migration sourced straight from the HTML rather than ported from an existing RN implementation. Built: the concern-type selector (4 options, verbatim HTML copy), the live routing hint (`fbRoutingText` — updates the instant a concern type is picked, *before* submit, ported from the `fbType.addEventListener('change', ...)` handler at ~line 2112), the description field (a `<textarea rows="5">` equivalent — see `AppFormField`'s new `minLines`/`maxLines` params below), the optional SR-code/email contact field, and submit validation (concern type + description required, contact optional) — ported verbatim from the `feedbackForm` submit handler (~line 2139-2151), including the random `FB-####` reference number and the exact "Submitted (FB-####) — forwarded to \<office\>." success-toast copy.
- **`lib/screens/auth/form_field.dart`** (`AppFormField`) — extended with optional `minLines`/`maxLines` params (default `null`/`1`, so every existing single-line caller is unaffected) so Feedback's description field could reuse this shared widget as a `<textarea>` equivalent instead of a one-off text field just for this screen.
- **`lib/screens/auth/select_field.dart`** (`SelectField`) — **real bug found and fixed**: the option-picker bottom sheet had no scroll control or max-height constraint (`showModalBottomSheet` defaulted to non-scroll-controlled, and its `Column` was unconstrained). This was invisible with Auth's original short program names, but Feedback's concern-type options are full HTML sentences ("A pantry service issue (printing, supplies, hygiene kits, tutoring, contests, WiFi)", etc.) and overflowed the sheet by 19px on a standard test viewport — a real overflow that would also clip content on an actual small-height device. Fixed by adding `isScrollControlled: true` plus a `ConstrainedBox(maxHeight: 80% of screen height)` + `SingleChildScrollView` around the option list. Regenerated Auth's own goldens to confirm the fix doesn't change its (already-short) list's appearance.
- **Router**: `AppRoutes.feedback` now builds `FeedbackScreen(onBack: () => Navigator.of(context).pop())` instead of `PlaceholderScreen` — this was the last placeholder route in the tree. Both existing entry points (Profile's "Feedback & Referral" row, Phase 7; Category Detail's `feedback-referral` links category, Phase 10) already `context.push(AppRoutes.feedback)`, so a plain pop correctly returns to whichever screen opened it — no `fromHome`/`fromList`-style dual-callback needed here, since every entry point wants the same "go back to where I came from" behavior.
- **Referral banner**: already fully built and wired in Phase 7 (`lib/screens/profile/referral_banner.dart`) — nothing new needed here, confirmed still correct (tap shows the "Referral link copied…" success toast, no real link/clipboard integration, matching the source's own stub).
- **Full regression**: ran the complete `flutter analyze` + `flutter test` suite (not just the new files) as this phase's own exit condition requires. Found and fixed one stale assertion unrelated to this phase's new code: `category_detail_screen_test.dart`'s "Submit a Concern" test still expected `PlaceholderScreen` from before this phase existed — updated to assert `FeedbackScreen`.
- **Removed**: the `test/widget_test.dart` "every not-yet-migrated route resolves to a `PlaceholderScreen`" loop test (now empty — Feedback was its last entry) — replaced with a dedicated "Feedback route resolves to FeedbackScreen" test, and `lib/screens/placeholder_screen.dart`'s import dropped from both the router and `widget_test.dart` since no route uses it anymore (the file itself is left in place, unused, rather than deleted, matching how other now-unused one-off files have been left alone elsewhere in this migration unless asked to clean up).
- **Tests**: `test/feedback_screen_test.dart` (5 cases — intro/fields render, routing hint updates live before submit, empty-submit shows the validation-error toast, a valid submit shows the success toast with reference+office and calls `onBack`, Back button calls `onBack`) and `test/golden/feedback_screen_golden_test.dart` (light+dark).

Two real bugs found this phase (both in shared widgets, exposed by this screen's richer content, not by anything specific to Feedback itself): the `SelectField` bottom-sheet overflow above, and a **test-authoring bug in my own first pass** — the toast-assertion tests initially used `pumpAndSettle()` after tapping Submit, which runs the `AppToast` widget's ~2s show/hold/fade animation to completion and asserts on an already-vanished toast; fixed to the same `pump()` + `pump(Duration(milliseconds: 200))` pattern already established in `drrm_screen_test.dart` (mid-animation, well within the 1.5s hold).

Verified: `flutter analyze` clean, all **193 tests pass** (`flutter test`), 2 new goldens generated plus Auth's 2 existing goldens regenerated (unchanged in appearance) after the `SelectField` fix.

On-device note: this is a scheduled native checkpoint (Migration.md's phases 4/7/10/16 cadence) — an on-device pass has **not** been run yet as part of this phase (see §24 below).

## 24. Recommended Next Step

Every phase in this plan (0 through 16) is now implemented on-screen, with `flutter analyze` clean and all 193 tests passing. What remains is exclusively **on-device verification**, not new feature work:

1. **Phase 10's still-outstanding on-device recheck** (see §17) — blocked since that phase on the user freeing up storage on the connected Android phone. This has been carried forward, unresolved, through every phase since.
2. **Phase 16's own final on-device checkpoint** — the last one in the RN plan's 4/7/10/16 cadence, and the migration's closing verification step: install the current build on a real device and walk every screen/theme, not just the two phases above but the full app, since this is the last checkpoint before considering the migration done.

Both should be resolved together once the phone's storage is freed — there is no more Flutter/Dart implementation work to do first. Separately, the visual-regression harness described in the original plan's §3/§4 (Playwright capture of `INDEX.HTML` + a Flutter-side capture + pixelmatch compare) was never stood up over the course of this migration; golden tests filled that role phase-by-phase instead. Whether to build the harness retroactively for a final full-app HTML-parity pass is a decision for the user, not something to start unprompted.
