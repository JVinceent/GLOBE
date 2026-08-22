# Deterministic visual testing harness

Established in Phase 0; reused by every later phase. Implements the pipeline
from Migration.md's Phase 0:

```
Original INDEX.HTML → fixed fixture/state → Playwright → /references/*.png
Expo Web             → Playwright           → /candidates/*.png
                                             → compare → /diffs/*.png
```

## Scripts

Run from `acicstance-app/`:

```
npm run visual:reference   # captures INDEX.HTML -> app/testing/references/*.png
npm run visual:candidate   # captures the running Expo Web dev server -> app/testing/candidates/*.png
npm run visual:compare     # pixelmatch diff -> app/testing/diffs/*.png + console report
npm run visual             # all three, in order
```

`visual:candidate` requires the web dev server already running (`npm run web`, or
`expo start --web`) and reachable at `http://localhost:8090` (override with the
`CANDIDATE_URL` env var).

Viewport for both captures is 390×844 — the exact size of the source's own
`.phone-frame` (INDEX.HTML `:root`/`.phone-frame` rule) — so reference and
candidate PNGs are pixel-dimension-compatible for a direct diff. Both captures
force `prefers-reduced-motion: reduce` for determinism.

`/references` is committed (it's the versioned baseline). `/candidates` and
`/diffs` are gitignored — they're regenerated per run and depend on whatever is
currently migrated.

## Status by phase

Reference states: `splash.png`, `auth.png` (Phase 0), `onboarding-0/1/2.png`
(Phase 3, reached via Guest — Guest/Log In/Sign Up all lead to the same
`enterOnboarding()`), `home.png` (Phase 4, reached by finishing onboarding via
Get Started), `inbox.png`/`inbox-expanded.png` (Phase 5, reached via the
Inbox tab, the second capture after tapping "View all"), `rewards.png`
(Phase 6, reached via the Rewards tab), `profile.png` (Phase 7, reached
via the Profile tab — both captures walk the flow as a guest, so `currentUser`
is `{name:'Guest', guest:true}` at capture time in both the source and the
candidate), `services-directory.png` (Phase 8, reached via Home's "View
More Services" link), `inventory.png` (Phase 9, reached via Home's Quick
Access "Inventory" tile), `category-detail.png` (Phase 10, WiFi — the first
category row, `kind:'items'`), `item-detail.png` (Phase 10, the Globe 5G
Connectivity Voucher — the second item card, `status.type:'unavailable'`),
`printing.png`/`printing-editor.png` (Phase 11, reached via Home's first
carousel card — the second capture after tapping the Print Settings pencil),
`school-supplies.png`/`school-supplies-cart.png` (Phase 12, reached via
Home's second carousel card — the second capture after adding the first
Granting item, Ballpen, to the cart), `hygiene.png`/`hygiene-cart.png` /
`reviewer-hub.png`/`reviewer-hub-cart.png` (Phase 13, reached via Home's
third/fourth carousel cards — the second capture of each after adding an
item, Reviewer Hub's specifically the digital "Recorded Lecture Access
Codes / Links" item to exercise its non-default 'Receive'/'✓ Received' verb
pair), `academic-contest.png`/`drrm.png` (Phase 14, reached via Home's
sixth/seventh carousel cards — single captures, since neither screen has an
"added"/cart state to exercise a second time), `faqs.png`/`faqs-expanded.png`
(Phase 15, reached via Home's Quick Access "FAQs" tile — the second capture
after expanding the first question), and `events-list.png`/`event-detail.png`
(Phase 15, reached via Home's "Check This Out" → "View More" — Event Detail
captured from the list, exercising the `fromList: true` return path).

- **Phase 1 (Splash)**: `candidates/splash.png` vs `references/splash.png` ->
  **0.46% mismatch**. The residual is only the reference's decorative
  phone-bezel corners, which this migration deliberately doesn't reproduce
  (see `app/components/Screen.tsx`).
- **Phase 2 (Auth)**: `candidates/auth.png` vs `references/auth.png` ->
  **~42% mismatch, EXPECTED and not a regression**. Almost all of it is the
  reference's giant buggy pill (see "Known source defect" below) plus the
  phone-bezel, neither of which the candidate reproduces on purpose. Eyeball
  the diff (`diffs/auth.png`) rather than chasing the percentage to zero —
  once the known-bug region is mentally subtracted, the remaining diff is
  just minor top-of-screen spacing from not rendering a fake status bar.
- **Phase 3 (Onboarding)**: `candidates/onboarding-{0,1,2}.png` vs the matching
  references -> **~6-7.5% mismatch each**. Content (headline/description/icon/
  dots/button label) matches exactly; the residual is the phone-bezel + fake
  status bar (as above) plus a small vertical offset in the text block and the
  `Ambient` glow's exact softness (SVG radial-gradient approximation instead
  of the source's `filter:blur`, since RN-web doesn't apply that `filter` —
  see `app/components/Ambient.tsx`).

- **Phase 4 (Home)**: `candidates/home.png` vs `references/home.png` ->
  **~47% mismatch, EXPECTED — driven by one already-documented gap, not a new
  defect**. The reference's "Free Printing" card is a tall photo hero
  (`.has-photo`, min-height 250px, source-embedded base64 image); the
  candidate's `ServiceCard` renders the plain-gradient variant instead
  (Phase 0's documented limitation — no extractable source file for that
  photo, see `Service['image']` in `app/data/types.ts`). That single card
  being ~40px shorter cascades into every section below it landing higher on
  screen than the reference, which is what most of the diff actually is —
  confirmed by comparing the two screenshots directly rather than trusting
  the percentage alone. Every other value on the screen (points balance,
  "4 rewards available" — independently re-derived from the same
  `redeemOptions`/`userPoints` filter the source itself computes it with —
  quick access labels, service name/desc, event cards, dots) matches exactly.
- **Fixed during this phase's own validation**: `ServiceCard`'s icon glyph
  (and its "Tap to open" arrow) rendered *completely invisible* on Expo Web
  until this phase — a real bug in the Phase 0 primitive, not a Phase 4 one,
  caught here because Home is the first screen that actually exercises it
  with production icons in the shipped app (earlier phases only exercised it
  indirectly). Root cause: in this environment's Chromium, an `<Svg>` that is
  a sibling of a preceding `position:absolute` element (the card's background
  `LinearGradient`) paints nothing unless it — or a wrapper around it —
  establishes its own stacking context (verified with an isolated repro
  outside React entirely, no RN/Reanimated/Expo involved). Fixed by wrapping
  the icon (and the card body generally) in a `position:'relative'` View;
  see the comment in `app/components/ServiceCard.tsx`. Worth remembering for
  any future component that layers an `<Svg>` over an absolutely-positioned
  gradient/image the same way. The fix was applied before this phase's native
  checkpoint ran, so the *unpatched* state was never tested on-device — but
  the isolated repro that found the bug (a hand-built page with no RN/
  Reanimated/Expo involved at all) points squarely at a react-native-web/
  Chromium-in-this-environment paint quirk, not something that plausibly
  reproduces in a real native renderer. The patched build renders the icon
  correctly on the real Android device used for this phase's native
  checkpoint (see NATIVE_SMOKE_TEST.md), and the `position:'relative'` fix is
  inert/harmless there regardless.

- **Phase 5 (Inbox)**: `candidates/inbox.png` / `inbox-expanded.png` vs the
  matching references -> **~15-16% mismatch each, EXPECTED**. Same root cause
  as the rest of the tab screens: this screen doesn't render the persistent
  top brand strip (`#homeTopStrip`), which Phase 4 scoped to the Home screen
  specifically rather than building it as shared tab-shell chrome (see the
  Phase 4 report) — its ~50px absence shifts everything below it up relative
  to the reference, which is most of this diff. Now Serving, the progress
  tracker (including the active stage's ring, done/active/pending segment
  colors), and every transaction row's date/name/id/points/status color match
  exactly, both collapsed and expanded.
- **Investigated, not a bug**: a `getByText('Free Printing').count()`
  sanity check during this phase's validation returned 3 instead of 1 after
  switching Home -> Inbox -> Home, which looked alarming at first. Root
  cause: React Navigation's bottom-tabs keeps inactive tab screens mounted
  (not unmounted) for fast switching, so once Inbox has been visited its
  Transaction History stays in the DOM in the background — and the source's
  own fixture data reuses service names as transaction names ("Free
  Printing" appears once in `txDefault` and again in `txMore`; same for
  School Supplies, Hygiene Kits, Reviewer Hub, DRRM). All 3 matches were
  real, correctly-rendered, differently-purposed elements, not a rendering
  defect — confirmed by inspecting each match's DOM position and ancestry.

- **Phase 6 (Rewards)**: `candidates/rewards.png` vs `references/rewards.png`
  -> **~34% mismatch, EXPECTED — same root cause as every other tab screen**.
  Rewards doesn't render the persistent top brand strip either (same Phase 4/5
  gap — see Inbox above), so its ~90px absence (the reference's fake status
  bar + brand strip combined) shifts every card below it up relative to the
  reference; that single offset accounts for nearly all of this diff, visibly
  confirmed by comparing the two screenshots directly (content lines up
  exactly once the vertical shift is mentally subtracted). Every value
  matches exactly: the balance number and its "10 pts = ₱1 · 10:1 conversion
  to Globe Rewards" subtitle, all three stats (Lifetime/Redeemed/Completed),
  every `redeemOptions` tile name/cost, the "10 pts = ₱1" rate label, every
  `earnRules` row and its `+N pts` (green), and the Points ledger rows —
  including the negative "−30 pts" entry, which the source colors
  `--text-secondary` (not red/error) and this migration preserves exactly
  rather than "fixing" it to look more like a typical negative-delta color.
  Functional checks: tapping a redeem tile or "View More →" fires the exact
  stub toast text (`Redeem <name> — this screen isn't built yet.` /
  `Redeem Points — this screen isn't built yet.`) with no wiring to a real
  transaction; "Redeem points" on the balance card scrolls the redeem card to
  the top of the viewport, mirroring `#redeemPointsQuickBtn`'s
  `scrollIntoView` — implemented via `onLayout` captured on a wrapper that is
  a **direct flex sibling** of the other top-level sections (not nested a
  level deeper inside `Reveal`'s child), since RN's `onLayout.y` is always
  relative to the immediate parent — nesting it one level too deep silently
  reported `y=0` every time during this phase's own testing, caught by
  patching `scrollTo` to log its calls rather than trusting the screenshot at
  a glance.

- **Phase 7 (Profile)**: `candidates/profile.png` vs `references/profile.png`
  -> **~9% mismatch, EXPECTED — same top-strip/status-bar gap as every other
  tab screen, just a smaller percentage of the frame this time**. Profile's
  content is a centered avatar block plus stacked cards rather than
  Home/Rewards' full-bleed hero cards, so the same ~90px vertical offset from
  the missing chrome accounts for a smaller share of total pixels — not a
  different root cause, confirmed by direct comparison: "Hello, Guest", the
  referral banner copy, both shortcut tiles ("1,240 pts"/"View Rewards",
  "Transactions"/"See history"), every Personal Information/Support/Settings
  row (including "Using the light theme" and the toggle states), and the
  section header text all match exactly once the offset is subtracted.
  Functional checks: the Dark Mode toggle is a REAL toggle this phase (not a
  temporary source-edit) — verified flipping it live re-themes every mounted
  screen (Home/Inbox spot-checked in dark mode with 0 console errors), and
  its `aria-checked`/`aria-disabled` attributes update correctly (see the bug
  note below); Personal details/Linked accounts/Language fire the exact stub
  toast text; "Refer a classmate" fires the exact success toast; both
  shortcut tiles route to the correct tab; "Feedback & Referral" correctly
  reaches Phase 16's still-placeholder `FeedbackScreen` (entry point only,
  per this phase's scope — the form itself is out of scope); Log out clears
  `currentUser`, shows the exact "Logged out." toast, and returns to Auth
  with no way back into the authenticated area (mirrors the source's
  one-way `enterOnboarding()`/`enterHome()` hand-offs).
- **Bug found and fixed during this phase's own testing**: the new `Toggle`
  component initially rendered `role="switch"` with no `aria-checked`
  attribute at all (confirmed via `outerHTML` inspection) — RN-web's
  `Pressable` doesn't reliably reflect `accessibilityState.checked` as
  `aria-checked` in this environment. Fixed by also passing the RN 0.71+
  `aria-checked`/`aria-disabled` props directly (a native no-op, a real DOM
  attribute on web) alongside `accessibilityState`, rather than relying on
  one mapping alone. Also fixed: the "Log out" row initially rendered
  `ProfileRow`'s default trailing chevron, which the source's
  `#profileLogout` button doesn't have (unlike every other actionable
  `.profile-row`) — fixed by passing `trailing={null}` explicitly.

- **Phase 8 (Services Directory)**: `candidates/services-directory.png` vs
  `references/services-directory.png` -> **~11% mismatch, EXPECTED — same
  top-strip/status-bar gap as every other tab-reachable screen**. All 7
  services render in source order with matching names, descriptions, and
  per-service gradient icon tiles (confirmed by direct comparison, not just
  the percentage). Functional checks: tapping "Free Printing" reaches the
  exact same `Printing` placeholder route the Home carousel card reaches;
  tapping "Student-to-Student Tutoring" (the one service with no `route`)
  fires the exact stub toast (`services[i].name + '— this screen isn't built
  yet.'`, source's own missing-space-before-the-dash text preserved
  verbatim); the back button returns to Home; a service opened from the
  directory pushes on top of the directory (so its own back button returns
  to the directory, not Home) rather than replacing it — a stack-based
  translation of the source's flat view-swap model, consistent with how
  Home's carousel taps already worked pre-Phase-8.
  **Same-destination verification** (Migration.md's critical requirement for
  this phase): `openServiceByIndex()` (~line 1887) is ONE function the
  source calls identically from both entry points; this migration mirrors
  that structure exactly rather than just visually matching it — Home.tsx's
  previously-inlined routing switch (flagged with a comment during Phase 4
  for this exact extraction) was pulled out into
  `app/navigation/openService.ts` this phase, and both `HomeScreen` and the
  new `ServicesDirectoryScreen` call that single implementation, so the two
  entry points cannot structurally drift apart. Re-verified Home's own
  carousel taps still route correctly after the extraction (Reviewer Hub ->
  `ReviewerHub`, 0 console errors).

- **Phase 9 (Inventory Root)**: `candidates/inventory.png` vs
  `references/inventory.png` -> **~10% mismatch, EXPECTED — the smallest of
  any tab-reachable screen so far**, same already-documented top-strip gap;
  every one of the 14 `inventoryCategories` rows matches exactly (icon glyph,
  per-row gradient — cycled through the same 4-pair palette as the source's
  `INV_GRAD`, not tied to any specific category — name, and status pill
  label/color), as does the intro copy, the info banner, and the "Sample
  availability..." disclaimer. Functional checks: a plain category (WiFi)
  correctly reaches the (still Phase-10-placeholder) `CategoryDetail` route
  with its `categoryId`; the 4 categories the source special-cases
  (`hygiene-granting`, `reviewer`, `contest`, `drrm`, ~line 3301-3304) each
  correctly reach their own existing service screen instead (`Hygiene`,
  `ReviewerHub`, `AcademicContest`, `Drrm` — the same destinations Home/the
  Services Directory reach for those services) with `fromHome: false` rather
  than `true`, matching the source's `openHygieneGranting(false)` etc.
  exactly (`fromHome` is that destination's OWN back-button target, not a
  "which button was tapped" flag — see the doc comment in
  `app/screens/Inventory.tsx`); the back button returns to Home; re-verified
  in dark mode (via Profile's real toggle) with 0 console errors throughout.
  **Status-type coverage**: the shared `StatusPill` (positive/attention/
  unavailable/informational) is unchanged and already generic — this
  screen's own category rows exercise positive, attention, and informational
  (matching the source's `inventoryCategories` exactly: zero of its 14
  categories carry an `unavailable` status at the row level, not a migration
  gap), while `unavailable` appears throughout the same fixture's nested
  `items`/`slots`/`materials` arrays (e.g. wifi's "Globe 5G Connectivity
  Voucher" -> `OUT OF STOCK`), which Phase 10's Category Detail will render.

- **Phase 10 (Inventory Category & Item Detail)**:
  `candidates/category-detail.png` vs the new reference -> **~4% mismatch,
  the lowest of any screen so far** (WiFi's category body is short — only 2
  items — so the top-strip offset has little content below it left to shift);
  `candidates/item-detail.png` -> **~15% mismatch, EXPECTED**, same
  already-documented gap. Both match exactly once the offset is subtracted.
  Every `kind` was exercised directly through the UI: `items` (WiFi — one
  `positive`/`attention`-style item, one `unavailable` one with a `next`
  date), `slots` with both a `materials` section (Thesis/Capstone Binding)
  and a `slots` section (Tutoring Program — including "Database Systems",
  `unavailable` with BOTH `queue` and `next` set, confirming Item Detail
  shows both as independent rows while Category Detail's list-card "next
  line" correctly shows only `next`, source's own next-over-queue priority),
  a summary-only `slots` category with neither array (Printing Service), and
  `links` (Feedback & Referral Mechanism — "Submit a Concern" correctly
  reaches the `Feedback` placeholder, "Request a Referral" fires the exact
  stub toast using the link's own label text). The `donated` tag (Donation
  Drive) renders correctly. `application` (`contest`/Academic Contest
  Support) is unreachable through the UI in BOTH the source and this
  migration — Inventory's own list (Phase 9) special-cases that id straight
  to its own service screen, exactly like `hygiene-granting`/`reviewer`/
  `drrm` — verified instead by structural equivalence: `application` renders
  through the exact same `SummaryCard`-only body already exercised live by
  Printing Service (`slots`, summary-only), gated by a separate `kind`
  check confirmed correct by `tsc`. Every action verb was tested end-to-end
  against the source's exact toast text: Borrow, Request, Reserve, Reserve
  Binding Slot, Join Queue, Notify Me — all fire with `'success'` type,
  matching `invPerformAction()`'s `showToast(msg, 'success')` exactly.

- **Phase 11 (Free Printing)**: `candidates/printing.png` vs the new
  reference -> **~41% mismatch**, `candidates/printing-editor.png` -> **~32%
  mismatch** — both EXPECTED and larger than most other screens for a
  specific, already-understood reason: the reference's hero shows the
  source's actual embedded photo (INDEX.HTML's base64 data URI, rendered
  faithfully since the reference capture loads the real file), while the
  candidate shows the documented gradient fallback (no extractable photo
  asset — see `Service['image']` in `app/data/types.ts`, unchanged from
  Phase 4/8/9's own printing-hero appearances) — the exact same
  already-accepted gap `home.png` has carried since Phase 4, now visible
  here too since the hero reuses `ServiceCard`'s `has-photo` treatment
  directly. Once that (plus the usual top-strip offset) is subtracted,
  every other pixel matches closely — confirmed by direct comparison, not
  just the percentage: back button position, printer icon, name/desc,
  upload box, the full Print Settings summary and editor (including the
  paper-size preview's dog-ear notch and rotated label, and every tile
  grid's selected-state highlight), and the total/points card all align.
  The one visible, deliberate deviation is the edit-pencil's active-state
  background: the source uses a two-tone gradient
  (`--blue-mid`->`--blue-deep`), this reuses the shared `IconButton`
  component's solid `--blue-light` active state instead of building a
  bespoke one-off control — a minor, consciously-accepted approximation.
  **Calculation fidelity**: `updatePrintTotal()`'s formula
  (`max(0.5, paperRate + qualityAdd + colorAdd) * copies`, points =
  `round(total * 10)`) was verified against multiple combinations live in
  the browser, matching the source exactly at every step (e.g. Legal +
  Draft + Black & White -> ₱1.75/18 pts; Short Bond Paper + Draft + Black &
  White -> ₱0.75/8 pts, the cheapest reachable combination — the `max(0.5,
  ...)` floor is never actually triggered by any combination of the
  source's own fixture values, matching the source exactly, not a gap in
  this port). **A real bug was found and fixed during this phase's own
  testing**: the "Custom Pages" tile's auto-focus (source's
  `justSwitchedToCustom`, ~line 2216) initially never focused the input —
  calling `.focus()` synchronously right after triggering the state change
  raced React's render, since the `TextInput` only mounts once `pagesIdx`
  actually becomes `1`. Fixed by deferring the focus call to a `useEffect`
  keyed on `pagesIdx`, confirmed working via `document.activeElement`.
  File selection was exercised with a real file through Playwright's file
  chooser (not simulated): the upload button correctly switches to its
  "has-file" state with the picked filename, and submitting without a file
  first correctly blocks with the exact `'error'`-type toast text ("Select
  a file to print first."); submitting with a file shows the exact
  `'success'`-type ticket toast (`Sent to print — ticket #24-NNNN.`) and
  returns to Home. `expo-document-picker` (this phase's one new
  dependency, a stock Expo SDK package) is used for the "local file
  selection" the phase requires — no backend printing was added anywhere.

- **Phase 12 (School Supplies)**: `candidates/school-supplies.png` vs the
  new reference -> **~11% mismatch**, `candidates/school-supplies-cart.png`
  -> **~11% mismatch** — both EXPECTED and in line with the smaller,
  offset-only diffs already seen on similarly-proportioned screens
  (`inventory.png` ~10%, `services-directory.png` ~11%): confirmed by direct
  screenshot comparison, not just the percentage, that the entire mismatch is
  the already-documented top-strip vertical offset — mode cards, item rows,
  icons, status colors, and stepper/button states all align once that's
  subtracted. **State separation** was exercised live, not just read from
  source: Scissors (`avail: 2`) was quantity-bumped to its ceiling and added
  in Granting mode, then Borrowing mode was selected — its item list and
  "No items selected yet" empty state rendered completely independently
  (Scissors' cart entry did not leak across modes); switching back to
  Granting showed Scissors still `✓ Added` at qty 2, confirming `ssQty`/
  `ssAdded`'s per-mode separation (~line 2373) holds. **Boundary behavior**:
  quantity steppers correctly disable at both `min:1` and `max:avail` in both
  the browse list and the Selected Items cart (verified on Scissors, `avail:
  2`); out-of-stock items (Folder, Correction Tape, Extra Bag) render frozen
  at `0` with a disabled "Unavailable" pill in both stat colors and controls;
  low-stock items (Scissors, Charger/Cable, Stapler — all `avail <=
  SS_LOW_STOCK`) show the amber "· Low stock" suffix. **Cart lifecycle**:
  Remove correctly deletes both the quantity and added-state for that item,
  reverting its row to a fresh, unlocked "Add Item" state (qty back to `1`);
  "+ Add another item" scrolls the item list back into view (verified via
  the ScrollView's actual `scrollTop`, not just a click); Continue fires the
  exact mode-specific toast text (`Request sent for 1 item type — pick up at
  the CICS help desk.` for Granting, `Borrow request sent for 1 item type —
  you'll be notified once it's ready.` for Borrowing, pluralizing "item
  types" correctly) and clears only the current mode's cart, leaving the
  other mode's in-progress cart untouched. **Shared destination**: reached
  identically from Home's carousel and the Services Directory (Phase 8's
  `openService()`, unchanged). **Entry-point back-button note**: like
  Printing (Phase 11), this screen's back button is pushed onto the root
  stack on top of whichever screen opened it — reached via the Services
  Directory, `goBack()` returns to the Directory rather than Home, even
  though the label reads "Back to Home". This is not a Phase 12 regression:
  it reproduces identically for Printing (verified live) and is rooted
  entirely in Phase 8's `openService()`/navigation-stack architecture, which
  Phase 12 does not touch — flagged here for whichever future phase
  addresses the shared navigation helper, not fixed in this one. Dark mode
  was verified via the real Settings toggle (not the old pre-Phase-7
  `themeStore.ts` trick) — surfaces, status colors, the mode-card gradient
  wash, and the cart card all re-themed correctly with zero console errors.

- **Phase 13 (Hygiene Essentials & Reviewer Hub)**: `candidates/hygiene.png`
  vs the new reference -> **~6% mismatch**, `candidates/hygiene-cart.png` ->
  **~7%**, `candidates/reviewer-hub.png` -> **~6%**,
  `candidates/reviewer-hub-cart.png` -> **~7%** — all EXPECTED and smaller
  than School Supplies' ~11% for the same reason `category-detail.png` (WiFi)
  was Phase 10's lowest: neither screen has a mode toggle, so there's less
  content below the top-strip offset left to shift. Confirmed by direct
  screenshot comparison that the entire mismatch is that same offset — item
  rows, icons, status colors, and the "✓ Received" added-state on the one
  digital item all align once it's subtracted. Both screens share one new
  component system this phase builds (`app/screens/resourceRequest/`:
  `ResourceItemRow`, `ResourceCart`, `useResourceRequestList`, `icons.tsx`),
  per Migration.md's explicit framing of why the two are one phase — verified
  they're genuinely shared, not just visually similar, by exercising the one
  real difference between them live: Reviewer Hub's per-item CTA verb
  (`item.action`/`item.addedLabel`) — "Borrow"/"✓ Borrowed" on the four
  physical items, "Receive"/"✓ Received" on the one digital item (Recorded
  Lecture Access Codes / Links) — while Hygiene's fixture omits both fields
  and correctly falls back to the shared default "Add Item"/"✓ Added".
  **Boundary behavior**: quantity steppers disable at both `min:1` and
  `max:avail` (verified on Hygiene's Toothbrush & Toothpaste, `avail: 3`,
  bumped to its ceiling, added, and confirmed locked in both the row and the
  cart); out-of-stock items (Alcohol/Sanitizer, Face Masks, Modules) render
  frozen at `0` with "Unavailable"; low-stock items (Toothbrush & Toothpaste,
  Recorded Lecture Access Codes / Links) show the amber suffix. **Cart
  lifecycle**: Remove reverts a row to a fresh unlocked state; Continue fires
  each screen's own exact toast text — Hygiene's `Request sent for 1 item
  type — pick up at the CICS help desk.` (identical wording to School
  Supplies Granting) vs Reviewer Hub's `Request sent for 2 resource types —
  the CICS help desk will process this shortly.` (deliberately different
  noun and tail, verified with 2 items added to confirm the plural form) —
  and clears the cart. **Two-entry-point back navigation** (`fromHome`) was
  the real design work this phase: the source's `hgReturnTo`/`rhReturnTo`
  unconditionally lands on Home when `fromHome` regardless of how many
  screens are actually on top of it (Home's `showShellView()` doesn't care
  what was showing before), so `navigation.popToTop()` is used instead of a
  plain `goBack()` for that branch — verified live via both screens' Home
  carousel card AND their Inventory row, confirming `popToTop()` always
  lands on Home while `goBack()` (used when NOT `fromHome`, since Inventory
  is guaranteed the immediate stack parent then) always lands on Inventory.
  This is a more faithful reproduction of the source than Phase 11/12's
  Printing/School Supplies, whose shared `goBack()`-only back buttons can
  land on the Services Directory instead of Home when reached that way (see
  Phase 12's note above) — not backported to those two locked phases, since
  neither directly required the change, but worth revisiting together if a
  future cleanup phase touches the shared navigation helper. Back-button
  aria-labels were preserved exactly as the source authors them — Hygiene's
  static "Back to Inventory" and Reviewer Hub's plain "Back" — regardless of
  `fromHome`, matching the source's own never-updates-the-label behavior.
  Dark and light mode both verified via the real Settings toggle, zero
  console errors throughout.

- **Phase 14 (Academic Contest Support & DRRM Assistance)**:
  `candidates/academic-contest.png` vs the new reference -> **~14%
  mismatch**, `candidates/drrm.png` -> **~17%** — both EXPECTED and larger
  than the compact list screens for a specific, understood reason: these two
  screens have enough content (6 support rows + promo + button; an emergency
  CTA + notice + 3 quick actions + 11 resource chips) that the already-
  documented top-strip offset pushes the reference's fixed-height frame
  capture to cut off content the candidate's scrollable capture still shows
  in full (the Request Assistance button on Academic Contest; the last two
  resource chips on DRRM) — confirmed by direct screenshot comparison that
  every pixel actually visible in both matches: icons, text, colors, the
  emergency button's red gradient and warning-triangle icon, the notice
  box's tint, and the 2-column resource-chip grid's row-pairing all align.
  **Academic Contest Support** is deliberately, verifiably NOT another
  inventory workflow (Migration.md's explicit warning): `acsItems` render
  through a plain, non-interactive `SupportRow` (no `StatusPill`, no
  stepper, no per-item CTA — confirmed by inspecting the rendered tree, not
  just the source) with exactly ONE screen-level action, "Request
  Assistance", which fires the exact toast (`Assistance request sent — the
  CICS Student Council will follow up.`) and was verified tappable
  repeatedly with no lock/"added" state change anywhere — there is
  genuinely no quantity, cart, or tracking concept on this screen at all.
  **DRRM** was verified "action-first" end to end: the emergency button
  (`GET EMERGENCY ASSISTANCE →`) fires its exact error-type toast
  (`Connecting you to the ACICStance Corner emergency support team — this
  screen isn't built yet.`); all three Quick Actions (Get Emergency Kit,
  View Evacuation Routes, Emergency Contacts) were each tapped and verified
  to fire their own exact stub toast (`<label> — this screen isn't built
  yet.`, default toast type) — per Migration.md, none of these were given
  real destinations. The resource chip grid (11 items) was confirmed
  non-interactive, matching the source's own lack of a click handler on
  `.drrm-resource-chip`. **Two-entry-point back navigation**: both screens
  reuse the exact `fromHome`-driven `popToTop()`/`goBack()` split this phase
  inherited from Phase 13's more careful source reading (`acsReturnTo`/
  `drrmReturnTo`, both present in the source despite Academic Contest not
  being grep-obvious under a differently-named variable) — verified live via
  both screens' Home carousel card AND their Inventory row for both
  screens. Back-button aria-labels are the source's plain, static "Back" for
  both (no destination noun), preserved exactly. Dark and light mode both
  verified via the real Settings toggle, zero console errors throughout.

- **Phase 15 (FAQs & Events)**: `candidates/faqs.png` vs the new reference
  -> **~5% mismatch**, `candidates/faqs-expanded.png` -> **~6%**,
  `candidates/event-detail.png` -> **~5%** — all EXPECTED and small, in line
  with the compact list screens, confirmed by direct screenshot comparison
  to be entirely the top-strip offset (the expand/collapse animation and
  90deg chevron rotation match exactly once it's subtracted).
  `candidates/events-list.png` -> **~56% mismatch, EXPECTED and much larger
  than any other screen so far, for an understood reason**: verified by
  direct comparison that all three events, photos, badges, and text
  genuinely match — the same top-strip offset that costs low-content
  screens a few percent costs this one far more because the content being
  shifted is three real photos (high-frequency, high-contrast pixel data)
  rather than flat icons/text, so the same few tens of pixels of vertical
  misalignment produces a disproportionately large pixel-diff percentage.
  **FAQ accordion**: verified each question opens/closes fully
  independently (no source behavior closes siblings) by expanding two
  non-adjacent questions simultaneously and confirming both stayed open
  with the other four untouched, then collapsing one and confirming only
  that one closed. **Event Detail's dynamic title**: verified with the
  longest event name (`Globe Empowers Student Innovators Through
  Launchpad 2026`), which wraps to two lines correctly next to the back
  button rather than overflowing — the one screen in this migration whose
  header title isn't static. **The "different return behavior" Migration.md
  calls out** was the real design work this phase: `fromList` (inverse of
  the `fromHome` pattern) was verified for BOTH directions live — opening
  the same event from Home's carousel closes back to Home (`popToTop()`,
  `fromList: false`), while opening it from the All Events list closes back
  to that list instead (`goBack()`, `fromList: true`, confirmed to land on
  the list and NOT Home). **Shared `EventCard`**: extracted out of
  `home/EventsSection.tsx` (Phase 4) into `screens/events/EventCard.tsx`
  with a `variant: 'carousel' | 'full'` prop — justified the same way
  Phase 11 extended `ServiceCard`, by the source's own CSS naming
  (`.event-card.full` is the literal same class, just width-overridden,
  ~line 454) rather than a separate component — verified Home's carousel
  is visually unaffected by the extraction (full-page screenshot, zero
  diff). **A real, previously-documented data gap was resolved this
  phase**: the Globe Launchpad event's description was left incomplete in
  `events.ts` since Phase 4 (the source line is too long to grep normally,
  containing an inline base64 image); Phase 15 re-extracted the full
  paragraph via a targeted search and the fixture now carries the complete,
  verified text. Dark and light mode both verified via the real Settings
  toggle across all three new screens, zero console errors throughout.

`capture-candidate.mjs` walks Splash -> Auth -> Guest -> Onboarding (all 3
slides) -> Home -> Inbox (collapsed then expanded) -> Rewards -> Profile ->
Home -> Services Directory -> Home -> Inventory -> Category Detail -> Item
Detail -> Home -> Free Printing (settings editor expanded) -> Home -> School
Supplies (with an item added to the cart) -> Home -> Hygiene Essentials
Granting (with an item added) -> Home -> Reviewer Hub (with the digital item
added) -> Home -> Academic Contest Support -> Home -> DRRM-Related Assistance
-> Home -> FAQs (first question expanded) -> Home -> All Events -> Event
Detail (reached from the list, exercising `fromList: true`) by waiting on
`document.title` (NavigationContainer sets it to the focused route name)
and text-based taps.
Extend it the same way as later phases add more reachable real screens; a
`linking` config on
`NavigationContainer` would let it jump
straight to a route instead, if that
becomes worth the setup.

## Known discrepancy carried from Phase 2 (not fixed here, out of Phase 3's scope)

While building Phase 3's `Ambient` component (ports INDEX.HTML's `.ambient`
glow, explicitly documented in the source as shared by "the Auth/Onboarding
entry experience"), it became clear Phase 2's Auth screen never got this
background glow — only Onboarding has it now. This is a real, minor visual
gap in the already-completed Auth screen, left as-is per this phase's
instructions to not revisit Phase 2 unless Phase 3 directly required it
(it doesn't — Onboarding renders correctly without touching Auth.tsx).
Wiring `<Ambient />` into `app/screens/Auth.tsx` is a one-line follow-up
whenever Phase 2 is revisited.

## Known source defect discovered during reference capture

`references/auth.png` shows a large vertical blue "pill" overlapping the Log
In/Sign Up form. **This is a real, reproducible bug in INDEX.HTML itself**, not
a capture artifact (verified with `elementFromPoint`, forced-repaint retries,
and a bounding-box query — see the Phase 0 report). Root cause: `.auth-tabs`
(INDEX.HTML ~line 160) never declares `position: relative`, so its absolutely
positioned child `.tab-pill` (meant to be a small sliding indicator sized to
the tab bar) resolves its `top/left/width/height` against the next positioned
ancestor up the tree, `.auth-content`, instead — stretching it to nearly the
full screen height.

Per Migration.md's "migrate what exists, preserve explicit stubs, do not
invent missing functionality" rule, this reference capture intentionally
preserves the bug as-is — reference captures must be mechanically faithful to
the source, not editorially corrected. **When Phase 2 (Authentication) builds
the real Auth screen, implement the evidently-intended small sliding pill**
(a rounded indicator sized to the Log In/Sign Up tab bar, per the surrounding
CSS's `width:calc(50% - 4px)`/`height:calc(100% - 8px)` authored against a
~44px-tall bar) — do not reproduce the giant-pill bug just to match this
reference image pixel-for-pixel. Flag this explicitly in that phase's
validation notes.
