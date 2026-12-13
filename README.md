# aCICStance

**Student services for the aCICStance Corner, College of Informatics and Computing Sciences,
Batangas State University (Alangilan).**

[![CI](https://github.com/JVinceent/GLOBE/actions/workflows/ci.yml/badge.svg)](https://github.com/JVinceent/GLOBE/actions/workflows/ci.yml)
[![Latest release](https://img.shields.io/github/v/release/JVinceent/GLOBE)](https://github.com/JVinceent/GLOBE/releases/latest)
![Platform](https://img.shields.io/badge/platform-Android%208.0%2B%20%7C%20Web-blue)
![Flutter](https://img.shields.io/badge/Flutter-3.47.2-02569B)

aCICStance replaces paper forms and chat messages with one tracked system. Students see what
is available, send requests and follow their status. Officers run the desk from a console in
the same app.

[Download for Android](https://github.com/JVinceent/acicstance-site/releases/latest) ·
[Website](https://jvinceent.github.io/acicstance-site/) ·
[Privacy notice](https://jvinceent.github.io/acicstance-site/privacy.html) ·
[Changelog](CHANGELOG.md)

---

## Contents

- [Features](#features)
- [Architecture](#architecture)
- [Getting started](#getting-started)
- [Configuration](#configuration)
- [Database](#database)
- [Testing and CI](#testing-and-ci)
- [Releasing](#releasing)
- [Security and privacy](#security-and-privacy)
- [Project status](#project-status)
- [Documentation](#documentation)
- [Contributing](#contributing)

## Features

| For students | For officers |
|---|---|
| Sign in with a school Google account or SR Code; guests can browse | Print queue and item requests |
| Free printing with status and queue tracking | Stock, print slots, events and FAQs |
| School supplies, hygiene kits, reviewers and borrowing | Member roles (admins) |
| Reservations, "Notify Me" and "Request again" | Transaction, inventory and stock records in Google Sheets |

Points, rewards and referrals are only partly available, and ratings and feedback are not yet
sent to officers. See [Project status](#project-status).

## Architecture

```
┌──────────────── Flutter app (Android, web) ─────────────────┐
│ screens ──► repository interfaces ──┬─ fixture   (offline)  │
│                                     └─ supabase  (live)     │
└──────────────────────────┬──────────────────────────────────┘
                           │ publishable key + user token
┌──────────────────────────▼───────── Supabase ───────────────┐
│ Auth · Postgres (Row-Level Security, RPCs) · Storage ·      │
│ Realtime                                                    │
└─────────────────────────────────────────────────────────────┘
```

Two principles shape the design:

1. **The server is the authority.** Prices, points, stock, queue numbers, reference codes and
   request status are decided in the database. The app may preview, never decide.
2. **The app runs without a backend.** Every repository has an offline implementation, used by
   default and by all app tests.

| Layer | Technology |
|---|---|
| App | Flutter 3.47.2, Dart, `go_router`, `provider` |
| Backend | Supabase (Postgres, Auth, Storage, Realtime) |
| Monitoring | Sentry |
| Testing | `flutter test`, pgTAP |
| Automation | GitHub Actions |

## Getting started

### Prerequisites

- Flutter **3.47.2** (stable), the version CI uses
- Chrome, or an Android device or emulator
- Only for database work: Node.js and Docker Desktop

### Quick start (offline)

No accounts or keys needed.

```bash
git clone https://github.com/JVinceent/GLOBE.git
cd GLOBE/acicstance_flutter
flutter pub get
flutter run -d chrome
```

Leave out `-d chrome` to pick a connected device.

## Configuration

To run against Supabase, copy `acicstance_flutter/env/example.json` to `env/dev.json` and ask a
maintainer for the values. `env/*.json` is gitignored; never commit it.

```bash
flutter run -d chrome --web-port=3000 --dart-define-from-file=env/dev.json
```

| Key | Purpose |
|---|---|
| `BACKEND` | `supabase` for the live backend |
| `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY` | Project address and public client key |
| `GOOGLE_WEB_CLIENT_ID` | Google sign-in |
| `REFERRAL_WEB_URL` | Public web app address, for shareable referral links |
| `SENTRY_DSN`, `SENTRY_ENVIRONMENT` | Crash reporting (optional) |

Google sign-in:

- Only `@g.batstate-u.edu.ph` accounts are accepted, enforced by the database.
- Web: add the origin you run on (such as `http://localhost:3000`) under Supabase →
  Authentication → URL Configuration → Redirect URLs.
- Android: the build's signing certificate SHA-1 must be registered in Google Cloud.
- SR Code sign-in needs none of the above.

## Database

Run from the repository root with Docker Desktop running:

```bash
npm install                  # once; installs the pinned Supabase CLI
npx supabase start           # local Postgres, Auth and Storage
npx supabase db reset        # re-apply all migrations
npx supabase test db         # pgTAP tests
```

Applying migrations to the hosted project is a maintainer task. Preview first, and always pass
`--remote` (the CLI targets the local stack by default):

```bash
npx supabase db push --remote --dry-run
npx supabase db push --remote
```

Migrations are **additive only**, so older app versions keep working.

## Testing and CI

From `acicstance_flutter/`:

```bash
flutter analyze                 # must report no issues
flutter test                    # unit, widget and golden tests
flutter test --update-goldens   # only when a visual change is intended
```

App tests never touch a live backend. CI runs analysis, the non-golden tests and the database
tests on every push and pull request. Golden tests were generated on Windows and are run
locally, because Linux renders fonts differently. Visual comparison with the original
prototype is described in [testing/README.md](acicstance_flutter/testing/README.md).

## Releasing

Releases follow `staging` → `main` → build → device test → publish.

1. Raise the version and build number in `pubspec.yaml` and add a changelog entry.
2. From `acicstance_flutter/`, run `.\scripts\build-release.ps1`. It needs the organisation
   signing key and `env/prod.json`.
3. Install the APK on a phone and test it.
4. Publish the APKs and update the version record in `app_config` so older installs are
   prompted to update.

See [docs/RELEASE_PLAN.md](docs/RELEASE_PLAN.md).

## Security and privacy

- Row-Level Security on every table; students read only their own requests and points.
- Roles are checked in the database, not only in the app.
- Only the Supabase URL and publishable key ship in the app. Service-role keys and other
  secrets never go in the app or the repository.
- Personal data is handled under the Data Privacy Act of 2012 (RA 10173), with consent recorded
  at sign-up.

Please report a security problem privately to a maintainer, not in a public issue.

## Project status

| Area | Status |
|---|---|
| Sign-in, profiles, catalog, printing, item requests, officer console | Available |
| Points, rewards, referrals | Partly available |
| Ratings, feedback, notifications | Planned |
| Reporting dashboard | Planned |

The full phase plan is in [BACKEND.md](BACKEND.md).

## Repository layout

| Path | Contents |
|---|---|
| `acicstance_flutter/` | The app |
| `supabase/` | Database migrations, tests and local configuration |
| `scripts/` | Google Sheets export script |
| `site/` | Homepage and privacy page source |
| `docs/` | Project documentation and proposal |
| `INDEX.HTML` | Original prototype, the visual reference |

## Documentation

| Document | For |
|---|---|
| [Project overview](docs/PROJECT_OVERVIEW.md) | The problem, goals and design in one place |
| [Officer runbook](docs/OFFICER_RUNBOOK.md) | Running the desk |
| [Sheets export setup](docs/SHEETS_EXPORT_SETUP.md) | Officer records in Google Sheets |
| [Backend design](BACKEND.md) | Schema, security model and roadmap |
| [Proposal](docs/proposal/proposal.pdf) | Business case |

## Contributing

Read [CONTRIBUTING.md](CONTRIBUTING.md) first. Branch from `staging`, use Conventional Commits
and open a pull request into `staging`. Never push directly to `main` or `staging`.
