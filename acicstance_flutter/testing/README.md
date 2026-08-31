# Visual-parity harness (Flutter)

Mirrors acicstance-app's `app/testing/` pipeline (Migration.md Phase 0), adapted for Flutter:

```
Original HTML (INDEX.HTML)
  → reference screenshots   (already captured by acicstance-app/app/testing/scripts/capture-reference.mjs)
  → Flutter golden tests    (test/golden/*_test.dart, run via `flutter test --update-goldens`)
  → export goldens as PNG into testing/candidates/
  → node scripts/compare.mjs → testing/diffs/*.png + mismatch % per screen
```

## Why one shared `references/` folder

Both the RN app and this Flutter app are being compared against the same
`INDEX.HTML`. Rather than re-running Playwright against the HTML a second
time (and maintaining two copies of the same PNGs), `scripts/compare.mjs`
reads directly from `../../acicstance-app/app/testing/references/`. If that
folder is ever regenerated (`npm run visual:reference` in `acicstance-app`),
Flutter's comparisons pick up the update automatically.

## Running a comparison

1. `flutter test --update-goldens` — (re)generates `.png` files under each
   golden test's `test/golden/failures/` or configured output location.
2. Copy/export the relevant golden PNGs into `testing/candidates/`, named to
   match the reference counterpart (e.g. `home.png`, `onboarding-0.png` — see
   `acicstance-app/app/testing/references/` for the full filename list).
3. `cd testing && npm install && npm run visual:compare`

Step 2 is a manual copy for now (Phase 0) since there is no feature UI yet to
capture meaningfully — every route is still `PlaceholderScreen`-backed. Later
phases should script this copy step once real screen goldens exist.

## Notes

- Flutter's golden tests render via Skia, not a browser — expect some
  antialiasing/font-hinting noise vs. the Playwright-captured HTML
  screenshots even on a pixel-perfect layout port. Judge mismatches, don't
  gate on zero.
- Behavioral parity (navigation, state, interactions) is validated
  separately, against the RN app's behavior — not against the HTML, and not
  through this pixel-diff pipeline. See the migration plan's "Validation
  strategy" section.
