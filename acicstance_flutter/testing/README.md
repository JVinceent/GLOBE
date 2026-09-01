# Visual-parity harness (Flutter)

Compares Flutter golden-test screenshots against the original HTML prototype:

```
Original HTML (INDEX.HTML)
  → reference screenshots   (testing/references/ — captured via Playwright against INDEX.HTML)
  → Flutter golden tests    (test/golden/*_test.dart, run via `flutter test --update-goldens`)
  → export goldens as PNG into testing/candidates/
  → node scripts/compare.mjs → testing/diffs/*.png + mismatch % per screen
```

## The `references/` folder

`testing/references/` holds the Playwright-captured screenshots of
`INDEX.HTML`, one per screen. These were originally captured by
acicstance-app's own Playwright harness during the RN migration and copied
here once acicstance-app was removed post-migration (see
`FLUTTER_MIGRATION.md`), so this is now the sole copy. If `INDEX.HTML` ever
changes, regenerate this folder with a fresh Playwright capture pass.

## Running a comparison

1. `flutter test --update-goldens` — (re)generates `.png` files under each
   golden test's `test/golden/failures/` or configured output location.
2. Copy/export the relevant golden PNGs into `testing/candidates/`, named to
   match the reference counterpart (e.g. `home.png`, `onboarding-0.png` — see
   `testing/references/` for the full filename list).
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
