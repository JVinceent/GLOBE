# aCICStance — Project Overview

The complete picture of the project in one place: why it exists, what it does, and how the
frontend and backend are built. For setup and day-to-day commands see the
[README](../README.md); for coding rules see [CLAUDE.md](../CLAUDE.md); for the detailed
backend design and phase plan see [BACKEND.md](../BACKEND.md).

Status as of 2026-11-25: backend phases B0–B5 are merged to `main`. Items marked
**planned** below are designed in BACKEND.md but not built yet.

---

## 1. What it is

aCICStance is a student-services app for the **aCICStance Corner**, a student-run pantry at
the College of Informatics and Computing Sciences (CICS), Batangas State University —
Alangilan. The Corner provides:

- free printing and thesis/capstone binding
- school supplies (granted or borrowed) and hygiene kits
- a reviewer hub and peer tutoring (CICSTEM Upgrade)
- limited support for academic contests
- DRRM (disaster preparedness) assistance
- a feedback and referral channel to the right College/University office

The app is proposed as a Globe-integrated platform under Globe's Student Grants track. The
full business case is in [docs/proposal/proposal.pdf](proposal/proposal.pdf).

## 2. The problem

The Corner first ran manually (paper forms, in person) from November to May. The pilot
logged 232 transactions and exposed these problems (proposal, Ch. 1):

| # | Problem | Evidence from the pilot |
|---|---|---|
| 1 | Students can't see what's available or where their request is | 3 of 7 services had zero transactions; students didn't know if supplies remained |
| 2 | The formal process is slower than the workaround | Students sent print jobs over Messenger/email instead |
| 3 | Forms need internet to open but must be submitted in person | Excludes students without data at the moment they need help |
| 4 | Activity happens outside the tracked system | 17 of 232 transactions couldn't be accounted for |
| 5 | No incentive to use the formal channel, no reportable metrics for a partner | — |

Printing was 203 of 232 transactions (87.5%), so the Corner worked as a print shop rather
than the full pantry it was meant to be.

## 3. Goals and how the app answers them

| Proposal objective | App feature | Status |
|---|---|---|
| 1. Real-time visibility of resources and requests | Live inventory and stock, request status tracker, live print queue ("Now Serving", "N ahead") | Built (B2–B4) |
| 2. One-tap, reusable requests | Print upload, item carts, "Request again" | Built (B3–B4) |
| 3. Verified on-site WiFi (Globe, OTP + Speedtest) | — | Planned (later) |
| 4. Reserve services in advance | Slot booking for printing/binding/tutoring, "Notify Me" on out-of-stock items | Built (B4) |
| 5. Points incentive (aCICSt Points → GlobeOne Rewards) | Points ledger; redeem, referrals | Ledger built (B3); redeem/referrals planned (B6) |
| 6. One logged system + feedback + transparency dashboard | Every request is a database row with an event history; feedback, ratings, reports | Logging built; feedback/ratings planned (B7), dashboard planned (B8) |

## 4. Users and roles

| Role | Who | Can do |
|---|---|---|
| Guest | Anyone, no account | Browse services, inventory, events, FAQs. Cannot request anything |
| Student | BatStateU student (`@g.batstate-u.edu.ph`) | Submit print jobs and item requests, book slots, track and cancel own requests, earn points |
| Officer | Corner officer | Everything a student can, plus the **Officer console**: print queue, item requests, stock, slots, events, FAQs |
| Admin | Lead officers | Everything an officer can, plus set member roles |

Roles live in `profiles.role` and are checked **in the database** (RLS and RPCs), not only
in the app. Officers can be pre-approved by email before they sign up (`role_grants`).

## 5. System overview

```
┌──────────────── Flutter app (Android, web; one codebase) ────────────────┐
│ screens/ ──► repositories (interfaces) ──┬─ fixture/   offline data      │
│                                          └─ supabase/  live backend      │
│ Student UI + Officer console (role-gated)                                │
└──────────────────────────┬───────────────────────────────────────────────┘
                           │ supabase_flutter (publishable key + user JWT)
┌──────────────────────────▼──────────── Supabase ─────────────────────────┐
│ Auth: Google (school domain) + SR Code/password                          │
│ Postgres: tables + Row-Level Security + RPC functions                    │
│ Storage: print-files bucket (private, per-user folders)                  │
│ Realtime: inventory, requests, queue counters, slots                     │
└──────────────────────────────────────────────────────────────────────────┘
        Sentry (crash reports)          GitHub Pages (homepage + privacy page)
```

Two principles shape the design:

1. **The server is the authority.** Prices, points, stock, queue numbers, reference codes
   and request status are decided by Postgres functions. The app may show a preview (e.g.
   the print total) but never decides.
2. **The app runs without a backend.** Every repository has an offline "fixture"
   implementation, used by default, by all tests, and for demos.

## 6. Frontend

### 6.1 Stack

| Concern | Choice |
|---|---|
| Framework | Flutter 3.47.2, Dart SDK ^3.13.2 |
| Platforms | Android (students), web (officer desk PC); iOS/desktop scaffolding present, not targeted yet |
| Navigation | `go_router` — 4 bottom tabs in a `ShellRoute`; detail screens outside the shell so the tab bar hides |
| State | `provider` + `ChangeNotifier` stores (theme, auth, toasts, notifications). No Riverpod/Bloc/GetX by design |
| Data access | Repository interfaces in `lib/data/repositories/`; async reads through the `LoadBuilder` widget |
| UI | Custom widgets with design tokens ported from the HTML prototype; Inter and Poppins (`google_fonts`); inline SVG icons (`flutter_svg`) |
| Theming | Light (default) and dark, read via `AppTheme.of(context).colors` |

### 6.2 Code layout (`acicstance_flutter/lib/`)

```
main.dart            App root: providers, repositories, Sentry wrapper
router/              Route table (AppRoutes) and service → route mapping
screens/             One file per screen + a same-named folder for its parts
widgets/             Shared building blocks (AppButton, StatusPill, Stepper, UpdateGate…)
state/               ChangeNotifier stores
models/              Immutable data classes (barrel: models.dart)
data/
  backend.dart       Chooses fixture or Supabase repositories at build time
  repositories/      Interfaces: auth, catalog, config, officer, points, request
  fixture/           Offline implementations
  supabase/          Supabase implementations (all Supabase code lives here)
  fixture_data/      The hard-coded data behind fixture/
content/             Fixed app copy (onboarding, privacy notice, DRRM, contest text)
theme/               Colors, spacing, typography tokens
observability.dart   Sentry setup (only active when a DSN is provided)
```

Dependency direction: screens → repositories → models. `data/` never imports UI code, and
no file outside `data/supabase/` knows Supabase exists.

### 6.3 Screens

| Area | Screens |
|---|---|
| Entry | Splash, Auth (sign in / sign up / Google), Finish your profile, Onboarding, Privacy notice |
| Tabs | Home, Inbox, Rewards, Profile |
| Services | Services directory, Printing, School supplies, Hygiene, Reviewer hub, Academic contest, DRRM, Inventory → Category → Item detail |
| Requests | Request status, In progress, To receive, To rate, Activity history, View request (with cancel) |
| Info | Events list/detail, FAQs, Feedback, Notifications |
| Officer console | Print queue, Item requests, Stock, Slots, Events, FAQs, Members & roles (admin) |

Some actions are deliberate stubs that show "this screen isn't built yet" until their
backend phase (e.g. Redeem, Rate service, DRRM quick actions). They're listed in CLAUDE.md
rule 1.

### 6.4 Notable behaviour

- **Update gate:** on launch the app compares its version with `app_config` and shows an
  "Update available" prompt, or a blocking screen below the minimum supported version.
- **Live updates:** inventory, queue and request screens reload when Supabase Realtime
  reports a change.
- **Accessibility:** reduced-motion respected (`Reveal` animations); both themes.

## 7. Backend (Supabase)

### 7.1 Services used

| Supabase part | Used for |
|---|---|
| Postgres | All data, business rules (RPC functions), Row-Level Security |
| Auth | Google sign-in and email/password (SR Code mapped to the school email) |
| Storage | `print-files` bucket: private, 20 MB limit, document MIME allowlist, one folder per user |
| Realtime | `inventory_items`, `inventory_categories`, `requests`, `queue_counters`, `request_items`, `slots` |
| Edge Functions | None yet. Planned for push notifications (B7) and future Globe/GCash integrations |

### 7.2 Data model (built)

| Area | Tables |
|---|---|
| Accounts | `profiles` (one per user, created by trigger), `role_grants` (pre-approved officer emails), `app_config` (versions, pickup location) |
| Catalog | `services`, `inventory_categories`, `inventory_items`, `inventory_links`, `print_options`, `events`, `faqs`, `rewards`, `earn_rules` |
| Requests | `requests` (one row per request, any service), `request_items` (cart lines), `print_jobs`, `request_events` (audit trail of every status change), `queue_counters` |
| Reservations | `slots`, `stock_watches` ("Notify Me") |
| Points | `points_ledger` (append-only; the balance is a sum, never a stored number) |

Planned tables: `redemptions` (B6), `feedback`, `ratings`, `notifications` (B7),
`donations` (B8). Full column lists are in BACKEND.md §3.2.

### 7.3 Request lifecycle

One `requests` table serves every service; the app's tabs are filters over it.

```
submitted ─► approved ─► queued ─► in_progress ─► ready ─► completed
    │            │          │            │
    └► rejected  └──────────┴────────────┴──► cancelled   (students: only before in_progress)
```

Item requests use a shorter path: granted items `submitted → ready → completed`; borrowed
items `submitted → ready → in_progress ("on loan") → completed ("returned")`. Completing a
request writes points to the ledger. Every transition is recorded in `request_events`.

### 7.4 Server functions (RPC)

Writes that matter never go straight into tables; they call these functions, which validate
input, recompute prices and points, and run atomically:

| Function | Purpose |
|---|---|
| `submit_print_request` | Creates a print request, prices it, issues a queue number |
| `create_request` | Item requests (supplies, hygiene, reviewer, inventory borrow/request); reserves stock |
| `reserve_slot` | Books the earliest open slot |
| `watch_item` | "Notify Me" on an out-of-stock item |
| `cancel_request` | Student (before work starts) or officer cancels; releases stock |
| `advance_request` | Officer moves a request to its next status |
| `set_user_role` | Admin changes a member's role |
| `complete_profile` | Finishes a Google user's profile (section, program, consent) |
| `my_points_summary`, `queue_ahead`, `queue_now_serving`, `slot_availability` | Read helpers |

Reference codes (e.g. `TXN-0001`) and queue numbers are generated in the database.

### 7.5 Security

- **Row-Level Security on every table.** Students read only their own requests and points;
  officers read all; catalog is public-read, officer-write. Helpers: `is_officer()`,
  `is_admin()`.
- **School-only accounts:** the sign-up trigger rejects emails outside
  `@g.batstate-u.edu.ph`. The Google picker's domain hint is only a convenience.
- **Secrets:** the app ships only the Supabase URL and publishable key. Nothing secret is
  in the client or the repo; `env/*.json` is gitignored.
- **Privacy:** Philippine Data Privacy Act (RA 10173). Consent is recorded at sign-up; the
  privacy notice is in-app and at the public site. Sentry is configured without personal
  data (`sendDefaultPii = false`).

### 7.6 Schema changes

Migrations live in `supabase/migrations/` (10 so far, `0001`–`0010`) and are the only way
the schema changes. They are **additive only**: older app versions must keep working, so
functions are never altered in a breaking way or dropped while a supported version uses
them (CLAUDE.md rule 8).

## 8. Authentication flow

1. **Continue with Google** (primary): Android uses the native account picker and sends
   the ID token to Supabase; web uses Supabase's OAuth redirect. First sign-in leads to
   **Finish your profile** (section, program, privacy consent).
2. **SR Code + password** (fallback): the SR Code is mapped to `<sr-code>@g.batstate-u.edu.ph`.
   The same address via Google and password ends up as one account.
3. **Guest**: local only, browse-only.

Sessions persist across restarts (`supabase_flutter`).

## 9. Technologies

| Technology | Version | Role |
|---|---|---|
| Flutter / Dart | 3.47.2 / ^3.13.2 | App for Android and web |
| go_router | ^16.2.4 | Navigation |
| provider | ^6.1.5 | State management |
| supabase_flutter | ^2.18.3 | Backend client (auth, queries, storage, realtime) |
| google_sign_in | ^7.2.0 | Native Google sign-in on Android |
| sentry_flutter | ^10.3.0 | Crash and error reporting |
| file_picker | ^10.3.4 | Choosing documents to print |
| shared_preferences | ^2.5.3 | Saved theme choice |
| package_info_plus | ^9.0.1 | App version for the update gate |
| url_launcher | ^6.3.3 | Opening links (download page, privacy page) |
| http | ^1.6.0 | HTTP client |
| flutter_svg | ^2.2.1 | Inline SVG icons |
| google_fonts | ^6.3.2 | Inter and Poppins fonts |
| Supabase (Postgres, Auth, Storage, Realtime) | CLI 3.0.0 | Backend |
| pgTAP | — | Database and security tests |
| GitHub Actions | — | CI |
| GitHub Pages | — | Public homepage and privacy page (`site/`), required by Google sign-in |
| Node.js | — | Runs the pinned Supabase CLI and the visual-comparison script |
| pixelmatch, pngjs | ^7 | Visual comparison of Flutter screens against the HTML prototype |

Exact versions of every package are locked in `acicstance_flutter/pubspec.lock` and
`package-lock.json`.

## 10. Testing and CI

| Layer | Tool | Scope |
|---|---|---|
| App | `flutter test` | 246 widget, unit and golden (screenshot) tests, all against fixture data |
| Static analysis | `flutter analyze` | Must report no issues |
| Database | pgTAP (`supabase test db`) | 9 test files, 132 assertions: RLS per role and the RPCs' rules |
| Visual parity | `acicstance_flutter/testing/` | Flutter goldens vs screenshots of `INDEX.HTML` |

CI (`.github/workflows/ci.yml`) runs on every push and pull request: Flutter analyze and
tests (goldens excluded, since they were generated on Windows and Linux renders fonts
differently), and a fresh local Supabase database with all migrations plus the pgTAP
tests. There is no automated deployment yet.

## 11. Environments and deployment

| Environment | What |
|---|---|
| Offline | Default `flutter run`; fixture data, no network |
| Local | Supabase in Docker (`npx supabase start`) for schema/RLS work |
| Hosted | One Supabase project; migrations applied manually with `npx supabase db push --remote` |

Configuration is passed at build time with `--dart-define-from-file=env/<name>.json`
(`BACKEND`, `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `GOOGLE_WEB_CLIENT_ID`,
`SENTRY_DSN`, `SENTRY_ENVIRONMENT`; template in `env/example.json`).

Distribution is **planned** (BACKEND.md §7.4): signed APK through Firebase App
Distribution for the officer pilot, Google Play for the members rollout, and the officer
web build on static hosting.

## 12. Status and roadmap

| Phase | Scope | Status |
|---|---|---|
| B0 | Repository layer: screens read data through interfaces | Done |
| B1 | Auth, profiles, privacy consent, update gate, Sentry, CI, Google sign-in | Done; release-build Google sign-in needs the release keystore SHA-1 |
| B2 | Live catalog and inventory | Done |
| B3 | Printing end to end: upload, pricing, queue, points, officer print queue | Done |
| B4 | Item requests, slot reservations, Notify Me, Request again | Done |
| B5 | Officer console: stock, slots, members, events, FAQs, desk cancel | Done; general approvals screen still open |
| B6 | Points balance from the ledger, redeem rewards, referrals | Planned |
| B7 | Feedback, ratings, notifications (in-app and push) | Planned |
| B8 | Reporting dashboard and CSV export for Globe | Planned |
| Later | GCash, one-time WiFi (OTP + Speedtest), GlobeOne conversion, offline submit queue | Designed for, not scheduled |

Known technical debt: screens call repositories directly. A thin per-screen view-model
layer is the next architecture step, done screen by screen.

## 13. History

1. **HTML prototype** (`INDEX.HTML`): a single-file mock-up of every screen. It's still the
   visual source of truth.
2. **React Native port**: rebuilt the screens as an app. Since removed.
3. **Flutter port** (Phases 0–16): the current app, matched screen by screen against the
   prototype. See `FLUTTER_MIGRATION.md`.
4. **Backend integration** (B0–B5): replaced fixture data and simulated submits with
   Supabase, and added the officer console.

## 14. Where to go next

| You want to… | Read |
|---|---|
| Run the app or the tests | [README](../README.md) |
| Write code that fits the project | [CLAUDE.md](../CLAUDE.md) |
| Change the database or add a phase | [BACKEND.md](../BACKEND.md) |
| Run the desk as an officer | [docs/OFFICER_RUNBOOK.md](OFFICER_RUNBOOK.md) |
| Understand the business case | [docs/proposal/](proposal/) |
