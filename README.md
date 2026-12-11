# aCICStance

Student-services app for the aCICStance Corner (CICS, BatStateU Alangilan): free printing,
school supplies, hygiene kits, reviewer hub, tutoring, academic-contest support, DRRM
assistance, aCICSt Points, events and FAQs, plus an officer console for the desk.

Flutter app on a Supabase backend. Backend phases B0–B5 are merged (auth, catalog,
printing, item requests, officer console); B6+ are planned in [BACKEND.md](BACKEND.md).
The app runs offline on built-in fixture data by default, so you can work on it
without any backend access.

## Repository layout

| Path | Contents |
|---|---|
| `acicstance_flutter/` | The app (Flutter/Dart). All app work happens here |
| `supabase/` | Database migrations, pgTAP tests, local config |
| `site/` | Public homepage and privacy page (GitHub Pages), required for Google sign-in |
| `docs/PROJECT_OVERVIEW.md` | The whole project in one page: problem, goals, frontend, backend, tech |
| `docs/OFFICER_RUNBOOK.md` | How officers run the desk with the app |
| `docs/proposal/` | Project proposal, pitch deck, presentation script (PDF) |
| `BACKEND.md` | Backend design and phase plan (schema, RLS, roadmap) |
| `INDEX.HTML` | Original HTML prototype; visual source of truth. Do not edit |
| `FLUTTER_MIGRATION.md`, `Migration.md` | History of the HTML → Flutter port |

## Requirements

- Flutter **3.47.2** (stable), the version CI uses
- Chrome, or an Android device/emulator
- Optional, for the local database: Node.js and Docker Desktop

## Run the app (offline)

No accounts or keys needed. Data comes from `lib/data/fixture_data/`.

```bash
cd acicstance_flutter
flutter pub get
flutter run -d chrome
```

Use `flutter run` without `-d` to pick a connected device.

## Run against Supabase

1. Copy `acicstance_flutter/env/example.json` to `acicstance_flutter/env/dev.json` and fill
   in the values. Ask a maintainer for them. `env/*.json` is gitignored; never commit it.
2. Run on a fixed port so the sign-in redirect works:

   ```bash
   flutter run -d chrome --web-port=3000 --dart-define-from-file=env/dev.json
   ```

Only the Supabase URL and publishable (anon) key belong in the client. Service-role keys
and other secrets never go in the app or the repo.

Set `REFERRAL_WEB_URL` to the public URL of the Flutter web app to enable shareable
referral links in native builds. Hosted web builds can use their own URL by default.
Referral activity reads from the `my_referral_overview` database function.

**Google sign-in notes**

- Only `@g.batstate-u.edu.ph` accounts are accepted (enforced by the database).
- Web: the origin you run on (e.g. `http://localhost:3000`) must be listed under
  Supabase → Authentication → URL Configuration → Redirect URLs.
- Android: Google only accepts builds signed with a keystore whose SHA-1 is registered in
  Google Cloud. Only the debug SHA-1 is registered today (see BACKEND.md B1).
- SR Code + password sign-in works everywhere and needs none of the above.

## Local database (optional)

For schema or RLS work. Run from the repo root with Docker Desktop running:

```bash
npm install                  # once; installs the pinned Supabase CLI
npx supabase start           # local Postgres/Auth/Storage
npx supabase db reset        # re-apply all migrations
npx supabase test db         # pgTAP tests
```

To apply migrations to the hosted project, preview first and always pass `--remote`
(CLI 3.x targets the local stack by default):

```bash
npx supabase db push --remote --dry-run
npx supabase db push --remote
```

Migrations are additive only: old app versions keep calling old functions.

## Tests

From `acicstance_flutter/`:

```bash
flutter analyze                 # must report no issues
flutter test                    # unit, widget and golden tests
flutter test --update-goldens   # only when a visual change is intended
```

Tests always use the fixture repositories and never touch a live backend.

CI (`.github/workflows/ci.yml`) runs `flutter analyze`, the non-golden tests, and the
database tests on every push and PR. Golden tests are skipped in CI because they were
generated on Windows and Linux renders fonts differently, so run `flutter test` locally
before opening a PR.

Visual comparison against the HTML prototype: see
[acicstance_flutter/testing/README.md](acicstance_flutter/testing/README.md).

## Contributing

Read [CONTRIBUTING.md](CONTRIBUTING.md) before your first change. In short: branch from
`staging`, use Conventional Commits, and open a pull request into `staging`. Never push
directly to `main`.

## Further reading

- [BACKEND.md](BACKEND.md): schema, security model, phase plan, open decisions
- [docs/OFFICER_RUNBOOK.md](docs/OFFICER_RUNBOOK.md): officer-facing guide
