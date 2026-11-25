# CLAUDE.md

Guidance for Claude Code (and humans) working in this repository.

## What this is

**aCICStance** — a student-services app for the aCICStance Corner (CICS, BatStateU Alangilan):
free printing, school supplies, hygiene kits, reviewer hub, tutoring, academic-contest support,
DRRM assistance, rewards (aCICSt Points), feedback/referral, events, FAQs. Proposed as a
Globe-integrated platform — business context lives in `docs/proposal/proposal.pdf`.

Current state: backend phases **B0–B5 are merged** (Supabase auth, catalog, printing, item
requests, officer console). The app still runs on local fixtures by default; Supabase is
opt-in via `--dart-define-from-file`. Remaining phases (B6+) are in [BACKEND.md](BACKEND.md) —
read it before touching data, state, auth, or anything that "submits".

## Repository layout

| Path | What it is |
|---|---|
| `acicstance_flutter/` | **The app.** Flutter (Dart), all active development happens here |
| `BACKEND.md` | Backend integration plan (Supabase) — the current roadmap |
| `FLUTTER_MIGRATION.md` | Historical record of the HTML → RN → Flutter port (Phases 0–16, all done) |
| `Migration.md` | Original phase spec for the port (historical) |
| `INDEX.HTML` | Original single-file prototype (~2.5 MB). Visual source of truth. Don't read it whole — grep it |
| `docs/proposal/` | Proposal, pitch deck, presentation script (PDFs). Business context, not code |
| `docs/OFFICER_RUNBOOK.md` | Day-to-day guide for officers running the desk |
| `agent-skills/` | Git **submodule** (third-party). Do not edit |
| `oracleJdk-26/` | Local JDK, gitignored. Ignore |

`acicstance-app/` (the old React Native port) was deleted; comments citing it are historical.

## Commands (run inside `acicstance_flutter/`)

```bash
flutter pub get
flutter analyze                 # must stay clean
flutter test                    # all tests must pass
flutter test --update-goldens   # only when a visual change is intended
flutter run                     # device/emulator; `-d chrome` for web
```

Visual-parity harness vs `INDEX.HTML`: see `acicstance_flutter/testing/README.md`.

Environment: Windows. Shell examples above are POSIX; PowerShell 5.1 has no `&&`.

## App architecture (`acicstance_flutter/lib/`)

```
main.dart          MultiProvider root: ThemeStore, AuthStore, ToastStore, NotificationsStore
router/            go_router. AppRoutes constants; ShellRoute = 4 bottom tabs
                   (home, inbox, rewards, profile); drill-down routes sit OUTSIDE the
                   shell so the tab bar hides. open_service.dart maps Service → route
state/             ChangeNotifier stores (provider). Deliberately minimal
models/            Plain immutable Dart classes, barrel-exported from models.dart
data/
  backend.dart     Picks fixture or Supabase repositories (BACKEND dart-define)
  repositories/    Repository interfaces — the only data API screens use
  fixture/         Offline implementations (default; used by all tests)
  supabase/        Supabase implementations
  fixture_data/    Hard-coded data behind fixture/, one file per domain
content/           Fixed app copy (not backend data)
screens/           One file per screen + a same-named folder for its parts
widgets/           Shared primitives (AppButton, StatusPill, Screen, ServiceCard, …)
theme/             Tokens ported 1:1 from INDEX.HTML CSS vars; light (default) + dark
```

Conventions:
- **State:** `provider` + `ChangeNotifier`. Don't add Riverpod/Bloc/GetX or a DI framework.
- **Theme:** read colors via `AppTheme.of(context).colors`. Use `AppSpacing`/tokens, no
  magic numbers. Light mode is the default.
- **Toasts:** all user feedback goes through `context.read<ToastStore>().show(msg, type)`.
- **Icons:** per-feature `icons.dart` files hold inline SVG strings (`flutter_svg`).
- **Animation:** use `Reveal` for staggered entry; respect reduced motion.
- **Comments:** existing doc comments cite INDEX.HTML line numbers/behaviour. Keep that
  style when porting behaviour; explain *why*, not what.
- **Tests:** one `test/<screen>_test.dart` per screen + goldens under `test/golden/`.
  `test/flutter_test_config.dart` swallows the offline google_fonts fetch error — expected.
  For toasts, use `pump()` + `pump(Duration(milliseconds: 200))`, NOT `pumpAndSettle()`
  (it runs past the toast's lifetime).

## Rules

1. **Explicit stubs stay stubs** until a BACKEND.md phase un-stubs them. A stub = a toast
   reading "… — this screen isn’t built yet." (Redeem, View/Cancel request, Rate service,
   DRRM quick actions, Personal details, Linked accounts, Language, the FAB, inventory
   `access`/`receive`). Un-stubbing one is a scoped decision, not a drive-by fix.
2. **Data access goes through repositories** (`lib/data/repositories/`, provided via
   `lib/data/backend.dart`). New code must not import `data/fixture_data/` directly; the few
   screens that still do are listed in BACKEND.md B0 "Deferred". Read async data with
   `LoadBuilder`. Fixed app copy (not backend data) lives in `lib/content/`.
   Screen tests use `test/helpers/test_app.dart` (`testApp` / `pumpTestApp`).
3. **The server is the authority** for prices, points, stock, queue numbers, reference
   codes, and request status. The client may *preview* (e.g. print total) but never decides.
4. **Never ship secrets in the app.** Only the Supabase URL + anon key go in the client
   (via `--dart-define`). Service-role keys and third-party secrets live in Edge Functions.
5. **Persistence:** session persistence via `supabase_flutter` and theme via
   `shared_preferences` are allowed. Don't cache other business data locally without a
   reason written down in BACKEND.md.
6. Keep `flutter analyze` clean and all tests green at every commit. Fixture-backed
   repositories keep tests/goldens offline and deterministic — don't point tests at a
   live backend.
7. Don't edit `agent-skills/`, `oracleJdk-26/`, or `INDEX.HTML`.
8. **Database changes are additive.** Old app installs keep calling old RPCs: add optional
   params / nullable columns / new `…_v2` functions; never alter or drop one still used by a
   version ≥ `app_config.min_supported_version` (BACKEND.md §3.5).
9. **Releases:** bump `version` *and* build number in `pubspec.yaml`; sign with the org
   keystore only (never generate a new one); add a `CHANGELOG.md` entry (BACKEND.md §7.4).

## Backend (planned — see BACKEND.md)

Supabase: Postgres + Auth + Storage + Realtime + Edge Functions. Schema lives as SQL
migrations under `supabase/migrations/` (repo root), RLS on every table, pgTAP tests under
`supabase/tests/`. Local stack via `npx supabase start` (needs Docker Desktop running).

Auth is **Supabase Auth** (not Clerk — decided in BACKEND.md §3.6): "Continue with Google"
locked to `@g.batstate-u.edu.ph` is primary, SR Code + password is the fallback, guests are
browse-only. Enforce the domain server-side; never rely on the client.

```bash
# from the repo root; CLI version pinned in package.json (run `npm install` once)
npx supabase start                       # local Postgres/Auth/Storage (Docker)
npx supabase db reset                    # re-apply migrations locally
npx supabase test db                     # pgTAP / RLS tests (local)
npx supabase db push --remote --dry-run  # preview what would reach the hosted project
npx supabase db push --remote            # apply migrations to the hosted project (ACICST)
# NOTE: CLI 3.x targets the LOCAL stack by default — always pass --remote for hosted.
# Models are hand-written (fromJson); `supabase gen types` is not used for Dart.
```

## Git

- Default branch `main`. Commit only when asked; branch for backend phases
  (e.g. `backend/b0-repositories`).
- Commit message style in history: short, lowercase-ish summaries ("inventory",
  "UI polish: adding items").
