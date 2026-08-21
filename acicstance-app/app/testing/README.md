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

Reference states: `splash.png`, `auth.png` (Phase 0), and `onboarding-0/1/2.png`
(the three onboarding slides, added in Phase 3 — reached via Guest, since
Guest/Log In/Sign Up all lead to the same `enterOnboarding()`).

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

`capture-candidate.mjs` walks Splash -> Auth -> Guest -> Onboarding (all 3
slides) by waiting on `document.title` (NavigationContainer sets it to the
focused route name) and text-based taps. Extend it the same way as later
phases add more reachable real screens; a `linking` config on
`NavigationContainer` would let it jump straight to a route instead, if that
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
