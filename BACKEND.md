# BACKEND.md — Backend Integration Plan

> **Status:** B0 ✅ (closed early — see B0 for what moved to later phases). **B1 is next.**
> **Revised:** 2026-11-08 — added D9–D12, API evolution/pagination/indexes (§3.5), ops &
> distribution (§7), compliance (§8.1), docs & handover (§10), checklist appendix.
> Then: D2 → Google sign-in (domain-locked) primary + SR Code fallback; Clerk rejected (§3.6).
> **Scope:** Replace the Flutter app's local fixtures and simulated submits with a real
> backend, and add the officer (admin) side the proposal requires (`docs/proposal/proposal.pdf` Ch. 4).

---

## 0. Decisions

Proposed defaults. ✅ = decided; ❓ = confirm before the phase that needs it.

| # | Decision | Proposed | Why | Needed by |
|---|---|---|---|---|
| D1 | Backend platform | **Supabase** (Postgres, Auth, Storage, Realtime, Edge Functions) | Relational data (inventory, requests, points ledger) fits Postgres; RLS handles student vs officer access without a custom API; Storage for print files; Realtime for the live queue; generous free tier; no server to run | B0 ❓ |
| D2 | Student login | **Primary: "Continue with Google"**, restricted to `@g.batstate-u.edu.ph`, via **Supabase Auth** (native Google sign-in). **Fallback: SR Code + password**, mapped to the same address. Guests unchanged (D3). **Clerk considered and rejected** — see §3.6 | Google proves the user is a real BatStateU student, removes password resets, and gives us the SR Code from the email. Same-address identities link into one account. Fallback covers students who can't use Google at that moment | B1 ✅ (email format ❓) |
| D3 | Guest mode | **Browse-only**, no requests | Guests can't be held accountable for stock or points | B1 ❓ |
| D4 | Officer/admin UI | **Officer screens in the same Flutter app**, gated by role, also built for web (desk PC) | Reuses models, repositories, and theme; one codebase for a small team. Supabase Studio is the stop-gap until B5 | B3 ❓ |
| D5 | First end-to-end slice | **Auth → Catalog → Printing** | Printing was 203 of 232 pilot transactions (87.5%) | ✅ |
| D6 | Out of scope for v1 | GCash, OTP WiFi, GlobeOne conversion, offline-first queue, group pooling/split-cost | Each depends on a third party or hardware; design hooks only | ✅ |
| D7 | Client integration style | **Repository layer** with Fixture + Supabase implementations, picked via `--dart-define` | Keeps 193 tests and goldens offline and deterministic; lets screens move one at a time | ✅ |
| D8 | Points rule for printing | **Flat +5 per completed print request** (from `earn_rules`, so officers can change it). The Printing screen's "or N aCICSt pts · 10 pts = ₱1" line is the *price in points* (10 pts = ₱1), not points earned — it stays as is | Decided 2026-11-08. Simpler, and students can't farm points by printing more pages | B3 ✅ |
| D9 | App distribution | **Pilot:** APK + in-app update prompt + Firebase App Distribution (officers), web build for the officer desk PC. **Rollout:** Google Play. **Later:** App Store | Most PH students are on Android; Play has a one-time fee and auto-updates; iOS needs a Mac + yearly fee — defer until after the pilot | B1 ✅ / Play before B6 ❓ |
| D10 | API style & evolution | **REST** (Supabase PostgREST) + **RPC functions**; no GraphQL/gRPC. RPCs change **additively only**; breaking changes get a new name (`…_v2`). Old app installs are gated by `app_config.min_supported_version` | Students won't all update — old APKs keep calling old RPCs | B0 ✅ |
| D11 | Infra we deliberately **don't** use in v1 | No Redis, load balancer, Kubernetes, custom server, Stripe/PayPal, SendGrid/Twilio, Mixpanel/GA | Scale is 40–1,500 users (pilot: 232 transactions in 7 months). Postgres + indexes is enough; reports come from our own DB | ✅ |
| D12 | Account ownership | Supabase, Google Play Console, Firebase, Sentry, domain, and the **signing keystore** are owned by an **org account** (ACICStance/CICS), with ≥2 officer admins | Officers graduate; personal accounts take the app with them | B1 ✅ |

---

## 1. Current state (what we're integrating into)

- Flutter app in `acicstance_flutter/`, all 16 product phases built, **zero network code**.
- **4 ChangeNotifier stores** (`lib/state/`): `AuthStore` (in-memory map, resets on launch),
  `ThemeStore` (shared_preferences), `ToastStore`, `NotificationsStore` (fixture-seeded).
- **17 fixture files** (`lib/data/fixture_data/`) imported **directly by ~28 screens/widgets** —
  there is no data-access seam yet.
- **Models carry display strings, not data:** `date: 'Dec 15'`, `pts: '15 pts'`,
  `timeAgo: '2h ago'`, `readySince: 'Ready since Dec 10'`, `delta: '−30'`.
- **Many entities have no id:** inventory items, resource items, school supplies are keyed by
  `name`; `User` has no id; the item-detail route is `/inventory/:categoryId/:itemName`.
- **Simulated writes** (toast only, random reference numbers):

  | Where | Today |
  |---|---|
  | Printing submit | random `#24-xxxx` ticket, file name only (no upload) |
  | School Supplies / Hygiene / Reviewer Hub "Continue" | toast + cart reset |
  | Inventory actions (Borrow, Reserve…, Join Queue, Notify Me, Request Support) | toast |
  | Feedback submit | random `FB-xxxx` |
  | Notifications mark-read | in-memory |
- **Explicit stubs** ("this screen isn’t built yet"): Redeem, View/Cancel request, Rate
  service, DRRM quick actions, profile Personal details / Linked accounts / Language, FAB,
  inventory `access`/`receive`, category links.

---

## 2. Target architecture

```
┌───────────────────────────── Flutter app (acicstance_flutter) ─────────────────────────────┐
│ screens/  ──►  stores (ChangeNotifier)  ──►  repositories (abstract)                        │
│                                               ├─ Fixture*Repository   (tests, goldens, demo) │
│                                               └─ Supabase*Repository  (dev / prod)           │
│ Student UI  +  Officer UI (role-gated, also web)                                             │
└───────────────┬───────────────────────────────────────────────────────────────────────────┘
                │ supabase_flutter (anon key + user JWT)
┌───────────────▼──────────────────────────── Supabase ──────────────────────────────────────┐
│ Auth (email/password; SR Code mapped)     Storage: print-files (private, per-user folder)  │
│ Postgres: tables + RLS + RPC functions    Realtime: requests, queue_counters, notifications│
│ Edge Functions: push notifications (FCM), later GlobeOne / WiFi OTP / GCash webhooks       │
└────────────────────────────────────────────────────────────────────────────────────────────┘
```

Principles:
1. **Writes that matter go through Postgres functions (RPC), not raw table inserts.**
   `submit_print_request`, `create_request`, `cancel_request`, `advance_request`,
   `redeem_reward`. Each validates input, recomputes price and points server-side, and runs
   atomically.
2. **Reads are plain selects** protected by RLS (students see their own rows; officers see all).
3. **Points are a ledger** (append-only); the balance is a sum, never a mutable column.
4. **Every status change is an event row** — this powers the stepper, the history, and reports.
5. **Human-readable reference codes** (`TXN-0512`, `REQ-0231`, `FB-1042`, queue `#24-01059`)
   are generated by the database, not the client.

---

## 3. Data model (Postgres)

### 3.1 Enums

```sql
user_role       : student | officer | admin
request_kind    : printing | supply_grant | supply_borrow | hygiene | reviewer
                | binding | tutoring | contest_support | drrm | wifi | other
request_status  : submitted | approved | rejected | queued | in_progress
                | ready | completed | cancelled
inventory_kind  : items | slots | application | links            -- matches InventoryKind
status_type     : positive | attention | unavailable | informational   -- matches StatusType
concern_type    : service | drrm | facility | other              -- matches ConcernType
ledger_reason   : request_completed | referral | signup | redemption | adjustment
```

### 3.2 Tables

| Table | Key columns | Notes |
|---|---|---|
| `profiles` | `id uuid PK = auth.users.id`, `sr_code unique`, `full_name`, `section`, `program`, `role user_role default 'student'`, `referral_code unique`, `referred_by uuid`, `created_at` | Created by trigger on sign-up |
| `services` | `id text PK` (slug: `printing`, `hygiene`…), `name`, `description`, `route`, `is_active`, `sort` | Gradients/icons stay client-side, keyed by `id` |
| `inventory_categories` | `id text PK` (`wifi`, `printing`, `borrowing`…), `name`, `icon`, `kind`, `blurb`, `donated`, `status_override`, `sort` | Ids already exist in fixtures |
| `inventory_items` | `id uuid PK`, `category_id FK`, `slug`, `name`, `sub`, `action`, `info`, `stock_total int`, `stock_available int`, `role text` (`item`/`material`/`slot`), `status_label`, `status_type`, `sort` | Status is derived from stock unless overridden |
| `slots` | `id`, `item_id FK`, `starts_at`, `ends_at`, `capacity`, `booked` | Printing / binding / tutoring reservations |
| `requests` | `id uuid PK`, `ref_code text unique` (`TXN-0001`), `user_id FK`, `service_id FK`, `kind`, `status`, `queue_number`, `pickup_location`, `notes`, `created_at`, `updated_at`, `ready_at`, `completed_at`, `rated boolean` | One row per student request, any service |
| `request_items` | `request_id FK`, `item_id FK`, `name`, `qty`, `is_loan`, `reserved` | Carts (supplies, hygiene, reviewer) and Inventory Borrow / Request. Name + loan flag copied at submit (B4) |
| `print_jobs` | `request_id PK/FK`, `file_path`, `file_name`, `page_count`, `page_range`, `copies`, `paper`, `quality`, `color`, `arrangement`, `unit_price numeric`, `total_price numeric` | Price computed by the RPC |
| `print_options` | `kind` (`paper`/`quality`/`color`/`arrangement`), `name`, `size`, `rate`, `add`, `sort` | Replaces `fixture_data/printing.dart`; officers can change prices |
| `request_events` | `id`, `request_id FK`, `from_status`, `to_status`, `actor_id`, `note`, `at` | Audit trail + stepper + reports |
| `queue_counters` | `service_id PK`, `day date`, `last_issued int`, `now_serving int` | Drives "Now Serving" and "N ahead" |
| `points_ledger` | `id`, `user_id`, `delta int`, `reason`, `request_id?`, `redemption_id?`, `note`, `created_at` | Append-only. View `points_balance` = sum |
| `earn_rules` | `id text PK`, `name`, `points int`, `is_active` | Replaces `earnRules` fixture |
| `rewards` | `id text PK`, `name`, `cost_points int`, `stock int?`, `is_active` | Replaces `redeemOptions` |
| `redemptions` | `id`, `ref_code`, `user_id`, `reward_id`, `points int`, `status` (`pending`/`fulfilled`/`rejected`), `fulfilled_by`, timestamps | Officer fulfils manually in v1 |
| `feedback` | `id`, `ref_code` (`FB-0001`), `user_id?`, `concern_type`, `description`, `contact`, `routed_office`, `status` (`new`/`forwarded`/`resolved`), `created_at` | Office routing table seeded from the map in `screens/feedback_screen.dart` |
| `ratings` | `request_id PK/FK`, `user_id`, `stars smallint 1–5`, `comment`, `created_at` | Un-stubs "Rate Service" |
| `notifications` | `id`, `user_id`, `title`, `body`, `request_id?`, `read_at`, `created_at` | Written by triggers on status change |
| `events` | `id`, `badge`, `name`, `description`, `starts_at`, `location`, `image_path` | Content; officers edit |
| `faqs` | `id`, `question`, `answer`, `sort` | Content; officers edit |
| `donations` | `id`, `donor_name?`, `items text`, `amount numeric?`, `received_at`, `logged_by` | For the transparency dashboard (B8) |
| `app_config` | single row: `latest_version`, `min_supported_version`, `download_url`, `maintenance_message?` | Readable by anyone (incl. signed-out). Drives the update prompt / force-update (§7.4) |

### 3.3 Request status → app screens

The app's "My Requests" tabs become **filters over one `requests` table**:

| App screen | Filter |
|---|---|
| Active Request card (Inbox top) | the user's newest request in `queued`/`in_progress` |
| Request Status | `submitted` / `approved` / `rejected` (approval-type kinds) |
| In Progress | `queued` / `in_progress` |
| To Receive | `ready` |
| To Rate | `completed` and `rated = false` |
| Activity History | `completed` / `cancelled` |

Stepper stages (`Uploaded → Queued → Printing → Ready`) are derived from `status` per `kind`
(a small client-side map), so `QueueStage` lists stop being stored data.

Item requests (B4) use a shorter path: given items go `submitted → ready → completed`;
borrowed items go `submitted → ready → in_progress → completed`, where `in_progress` reads
"On loan" and `completed` means returned. Stepper: Requested → Ready → Picked up, or
Requested → Ready → On loan → Returned.

Allowed transitions (enforced in `advance_request`):

```
submitted ─► approved ─► queued ─► in_progress ─► ready ─► completed
    │            │          │            │
    └► rejected  └──────────┴────────────┴──► cancelled   (student: only before in_progress)
```

On `completed`: insert `points_ledger` row (from `earn_rules` / D8), release reserved stock
for borrow kinds when returned, create a notification.

### 3.4 Row-Level Security (summary)

| Table | Student | Officer/Admin |
|---|---|---|
| `profiles` | read/update own (not `role`) | read all; admin updates `role` |
| catalog (`services`, `inventory_*`, `print_options`, `rewards`, `earn_rules`, `events`, `faqs`) | read | read/write |
| `requests`, `request_items`, `print_jobs`, `request_events` | read own; write **only via RPC** | read all; write via RPC |
| `points_ledger`, `redemptions` | read own; write via RPC | read all |
| `feedback` | insert; read own | read/update all |
| `notifications` | read/update `read_at` own | insert (via trigger) |
| Storage `print-files/<user_id>/…` | upload/read own folder | read all (signed URLs) |

Role check: `public.is_officer()` SQL helper reading `profiles.role` (or a custom JWT claim
via an auth hook, if it becomes a performance concern).

### 3.5 Indexes, pagination, API evolution

**Indexes** (the only performance work v1 needs — no caching layer, D11):
- `requests (user_id, created_at desc)` — student history / My Requests
- `requests (status, service_id, created_at)` — officer queues
- `points_ledger (user_id, created_at desc)`, `notifications (user_id, read_at, created_at desc)`
- `request_events (request_id, at)`, `inventory_items (category_id, sort)`
- Unique: `profiles.sr_code`, `profiles.referral_code`, every `ref_code`
- Every RLS policy column (`user_id`) is indexed; check slow queries in Supabase's query
  performance view before adding anything else.

**Pagination:** keyset (cursor), not offset — `where (created_at, id) < (:last_created_at,
:last_id) order by created_at desc, id desc limit 20`. Stable while new rows arrive.
Applies to Activity History, points ledger, notifications, feedback, and all officer lists.
Catalog lists are small and load whole.

**API evolution (D10):**
1. Add, never change: new optional parameters with defaults, new columns nullable or
   defaulted, new RPCs instead of altered signatures (`submit_print_request_v2`).
2. Removing or renaming a column/RPC happens only after `min_supported_version` has moved
   past every app version that used it.
3. Each RPC has a header comment: purpose, params, errors, first app version using it —
   this *is* the API reference (§10).

### 3.6 Authentication design (D2)

**Provider: Supabase Auth.** Methods enabled: Google, Email (password). Nothing else in v1.

| Path | Flow | Result |
|---|---|---|
| **Continue with Google** (primary) | `google_sign_in` shows the native account picker → ID token → `supabase.auth.signInWithIdToken(provider: google)` | Session; profile created by trigger if new |
| **SR Code + password** (fallback) | App maps `SR Code → <sr>@g.batstate-u.edu.ph` → `signInWithPassword` / `signUp` | Same account as Google if the address matches (identity linking) |
| **Guest** | No auth call; local guest user | Browse-only (D3) |

**Domain lock** (server-side — the Google `hd` parameter is only a UI hint):
- A *before-user-created* auth hook (or a check in the sign-up trigger) rejects any email not
  ending in `@g.batstate-u.edu.ph`. Officers/admins use the same domain.
- The app passes `hd=g.batstate-u.edu.ph` so the picker pre-filters to school accounts.

**SR Code:** derived from the email's local part when it matches the SR Code pattern;
otherwise the student is asked for it once after first sign-in (`profiles.sr_code` stays
unique). Section and program are collected on first sign-in the same way (onboarding step
replaces the sign-up form's extra fields for Google users).

**Identity linking:** a student who first used SR Code + password and later uses Google
(same address) ends up with one account. Requires the SR-mapped address to be the student's
**real** address — hence D2's email-format check.

**Why not Clerk** (evaluated 2026-11-08):
- Supabase Auth already covers Google + password + domain lock; Clerk adds no needed capability.
- Clerk's main strength is prebuilt UI (strongest on web/React); our auth UI is custom and
  must match `INDEX.HTML`.
- Clerk users live outside Postgres → webhook sync into `profiles`; user ids become text,
  not `uuid`; RLS uses `auth.jwt()->>'sub'` instead of `auth.uid()` — more moving parts.
- Its Flutter SDK is less mature than `supabase_flutter`.
- A second vendor = a second account to hand over every year (D12).
- Revisit only if we need enterprise SSO, many social providers, or a web-first React app.

**External setup (org-owned, D12):**
- Google Cloud project: OAuth consent screen (scopes `openid`, `email`, `profile` only),
  client IDs for Android (SHA-1 of the **release** and debug keystores), iOS (later), and Web
  (used by Supabase + the officer web build).
- **BatStateU IT approval:** the university's Google Workspace admin can block third-party
  apps from school accounts — confirm the app is allowed before B1 ships (§11 Q10).

**Rate limiting:** Supabase Auth's built-in limits for sign-up/login/reset; RPC-level checks
for writes (e.g. max open requests per student, max feedback per hour) raising a clear error
the app maps to a toast.

---

## 4. Flutter integration design

### 4.1 Repository layer (new: `lib/data/repositories/`)

```
lib/data/
  repositories/
    auth_repository.dart          abstract AuthRepository
    catalog_repository.dart       services, inventory, print options, events, faqs
    request_repository.dart       create/list/watch/cancel requests, print upload
    points_repository.dart        balance, ledger, rewards, earn rules, redeem
    feedback_repository.dart      feedback, ratings
    notification_repository.dart  list/watch/mark read
    officer_repository.dart       queue, advance status, stock edits (B5)
    config_repository.dart        app_config: latest/min version, download URL
  fixture/   Fixture*Repository   — wraps today's fixtures; default for tests
  supabase/  Supabase*Repository  — real implementation
  backend.dart                    picks implementation from --dart-define=BACKEND
```

Wiring in `main.dart`: repositories are provided with `Provider<…Repository>` above the stores.

```bash
flutter run                                          # BACKEND=fixture (default, offline)
flutter run --dart-define=BACKEND=supabase \
            --dart-define=SUPABASE_URL=... \
            --dart-define=SUPABASE_ANON_KEY=...      # or --dart-define-from-file=env/dev.json
```

`env/*.json` is gitignored; commit `env/example.json` only.

### 4.2 Model changes

- Add `fromJson` (hand-written; no codegen — matches the project's no-codegen rule).
- Replace display strings with data: `DateTime createdAt`, `int points`, `int delta`,
  `int? queueNumber`. Formatting moves to `lib/utils/format.dart`
  (`formatShortDate`, `formatPoints`, `timeAgo`, …).
- Give every entity an `id`. Item routes become `/inventory/:categoryId/:itemId`.
- `User` gains `id`, `role`, `referralCode`.
- Fixtures are updated to the new shapes so goldens stay pixel-identical.

### 4.3 Async state

Screens currently assume data is synchronous. Add one small sealed type — no new framework:

```dart
sealed class Load<T> { }          // Loading, Loaded(T), Failed(Object error)
```

Shared `LoadingView` / `ErrorView` (with retry) widgets; reuse `EmptyState`.
Realtime-backed lists expose `Stream<T>` from the repository; stores subscribe and
`notifyListeners()`.

### 4.4 Store changes

| Store | Change |
|---|---|
| `AuthStore` | Delegates to `AuthRepository`; listens to `onAuthStateChange`; session persists (now allowed — see CLAUDE.md rule 5). Router `redirect` uses it (logged-in users skip Auth/Onboarding) |
| `NotificationsStore` | Realtime stream from `notifications` |
| new `RequestsStore` | Active request + My Requests counts, realtime |
| new `PointsStore` | Balance + ledger; refreshes on request completion |
| `ToastStore`, `ThemeStore` | unchanged |

---

## 5. Phases

Each phase: own branch, `flutter analyze` clean, all Flutter tests green, pgTAP tests green,
demo on a real device. Fixture mode must keep working after every phase.

### B0 — Foundation & data-access seam *(no visible change)* — ✅ closed 2026-11-08
Branch `backend/b0-repositories`. Closed early by decision: the rest of the screen migration
moves into the phase where each screen gets live data (no point refactoring a screen twice).

**Built**
- Restored a green test baseline (tests/goldens had drifted from the UI polish; fixed the
  "Your Ticket" card showing the Now Serving number). Shared harness `test/helpers/test_app.dart`.
- `lib/data/repositories/`: `CatalogRepository`, `PointsRepository`, `RequestRepository`
  (async interfaces) + `lib/data/fixture/` implementations; `lib/data/backend.dart`
  (`Repositories` bundle, `--dart-define=BACKEND=fixture|supabase`, fixture default).
- `Load<T>`, `LoadBuilder` (+ `LoadingView`, `ErrorView`, `errorBuilder`). Load errors are
  **reported** via `FlutterError.reportError`, never swallowed.
- `ServiceHero` (hero card loaded by id; back button survives loading/failure).
- `lib/content/`: fixed app copy that stays client-side (onboarding, program list, contest
  support rows, DRRM quick actions/resources, low-stock threshold).
- Migrated: FAQs, All Events, Rewards, Printing, School Supplies, Hygiene, Reviewer Hub,
  Academic Contest + DRRM (heroes), Inbox, Activity History, the four My Requests screens.
- 195 tests pass, goldens unchanged, `flutter analyze` clean.

**Deferred → where it now lives**
| Item | Moves to |
|---|---|
| Supabase CLI init, `supabase_flutter`, `env/example.json`, CI workflow | B1 |
| `AuthStore` behind an `AuthRepository` | B1 |
| Home (services/events), Services Directory, Inventory, Category/Item/Event detail, router lookups (`services[index]`, category/item/event by id) | B2 |
| Model refactor (§4.2: typed dates/points, ids, `itemId` route, `format.dart`) | per domain, when its Supabase repository is written (B2+) |
| Home + Profile points balance | B6 |
| `NotificationsStore` behind a `NotificationRepository` | B7 |

Until then those files still import `data/fixture_data/` — allowed only for the items above
(CLAUDE.md rule 2 applies to all new code).

### B1 — Auth & profiles — 🟡 in progress (branch `backend/b1-auth`)
**Done (2026-11-08):** Supabase CLI + `supabase/` (CLI pinned in root `package.json`);
migrations `0001` (profiles, app_config, sign-up trigger with domain lock, RLS, roles) and
`0002` (privacy consent, enforced server-side) — **pushed to hosted ACICST 2026-11-08**; 25 pgTAP tests; `AuthRepository` (fixture +
Supabase), SR Code login/sign-up, session restore; `ConfigRepository` + `UpdateGate`;
DRAFT Privacy Notice + consent checkbox; Sentry wiring (off until `SENTRY_DSN` is set);
CI workflow; `env/example.json`.
**Google part done (2026-11-09):** Google Cloud project "aCICStance" owned by the Corner's
Gmail (consent screen published — basic scopes only; homepage + privacy page on GitHub Pages
`jvinceent.github.io/acicstance-site`, source in `site/`); Web client (Supabase) + Android
client (debug SHA-1). App: **Continue with Google** on the Auth screen (native picker →
`signInWithIdToken`; web build uses the OAuth redirect), shown only when
`GOOGLE_WEB_CLIENT_ID` is set; first sign-in → **Finish your profile** (section, program;
consent recorded by `complete_profile`, migration 0009; SR Code comes from the email);
personal Gmail refused by the trigger. Pre-approved roles via `role_grants` (0008).
Privacy Notice final (2026-11-09).
**Open:** custom SMTP so
confirmation emails reach SR Code sign-ups; Sentry project + DSN; release keystore (then add
its SHA-1 as a second Android client); push 0008/0009 to hosted; move the site repo to a
Corner-owned GitHub account.

- **Setup (carried from B0):** Supabase CLI + `supabase init` at repo root (`supabase/`
  committed); link the `acicstance-dev` project; add `supabase_flutter`; `env/example.json`
  (+ gitignored `env/dev.json`); `Repositories.supabase()` in `backend.dart`.
- **CI (carried from B0):** GitHub Actions — `flutter analyze` + `flutter test` on every
  push/PR (§7.2).
- `AuthRepository` interface + fixture implementation (today's in-memory behaviour);
  `AuthStore` delegates to it.
- Migration: `profiles`, `user_role`, sign-up trigger, `referral_code` generator, RLS,
  **domain-lock hook** (§3.6).
- Google Cloud OAuth setup (org-owned) + Supabase Google provider; add `google_sign_in`.
- `SupabaseAuthRepository`:
  - **Continue with Google** (native picker → `signInWithIdToken`) — new button on the Auth
    screen, styled to the existing design.
  - SR Code + password fallback: sign up (SR Code, name, section, program, password,
    referral), log in, password reset (email to the SR-mapped address).
  - First-sign-in completion step for Google users: confirm SR Code (pre-filled from email),
    section, program, optional referral code.
  - Log out (also signs out of `google_sign_in`), guest.
- Duplicate SR Code → same "already has a profile" toast as today.
- Router `redirect`: restore session on launch; Onboarding shown once per account.
- Seed one `officer` and one `admin` account for dev.
- **Release plumbing** (first build real people install):
  - `app_config` table + update check on launch: newer version → "Update available"
    (download button); below minimum → blocking "Please update to continue" (§7.4).
  - Release signing keystore created, stored in the org's vault, backed up (§7.4).
    **TODO (before the first student build):** get its SHA-1 (`keytool -list -v -keystore
    <file> -alias <alias>`) and add it in Google Cloud → Clients → Create client → Android
    (package `com.acicstance.acicstance_flutter`). Without it, Google sign-in fails on
    release builds; only the debug SHA-1 is registered today.
  - Sentry wired in (§7.5).
  - Privacy notice + consent checkbox on Sign Up (§8.1).
- CI adds `supabase db reset && supabase test db`.
- **Exit:** sign up on device A, log in on device B; Google sign-in with a school account
  works on a release-signed APK; a personal `@gmail.com` account is rejected; SR Code +
  password and Google for the same address land in one account; RLS test: a student can't
  read another student's profile or change their own `role`; bumping
  `min_supported_version` blocks an older APK.

### B2 — Catalog (read-only) → *objective 1: "visibility"* — 🟡 on hosted (branch `backend/b2-catalog`, not merged)
**Done (2026-11-08):** migrations `0003` (catalog tables, `inventory_items_display` view deriving
status/subtitle from stock, RLS: everyone reads, officers write, realtime on inventory) and
`0004` (content generated from the fixtures by `acicstance_flutter/tool/gen_catalog_seed.dart`);
14 pgTAP tests (39 total); `SupabaseCatalogRepository` (services with app-side styles from
`lib/content/service_styles.dart`, events, FAQs, inventory, print options, live
`inventoryChanges()`); `LoadBuilder.reloadOn` (quiet refresh); Home, Services Directory,
Inventory, Category/Item/Event detail now read the catalog (router `_Resolve` loads by id);
`test/live` checks the repository against a real stack (incl. realtime).
`0003`/`0004` pushed to hosted 2026-11-08. The request lists were reconciled with the
inventory in B4.
**Open:** Inventory's "Sample availability" footer copy is now inaccurate in Supabase mode.

- **Carried from B0:** move Home (services/events), Services Directory, Inventory,
  Category/Item/Event detail and the router's fixture lookups onto `CatalogRepository`;
  model refactor (§4.2) for catalog models.
- Migrations + seed (from current fixtures): `services`, `inventory_categories`,
  `inventory_items`, `print_options`, `events`, `faqs`, `earn_rules`, `rewards`.
- Inventory status derived from `stock_available` (positive / attention / unavailable).
- Realtime on `inventory_items` so availability updates live.
- Officers edit via Supabase Studio (temporary, until B5).
- **Exit:** changing stock in Studio updates the Inventory screen on device within seconds.

### B3 — Printing end-to-end → *the 87.5% use case* — 🟡 on hosted (branch `backend/b3-printing`, on top of B2, not merged)
**Done (2026-11-08):** migration `0005` — `requests`, `print_jobs`, `request_events`,
`queue_counters` (daily, Asia/Manila), `points_ledger` (once per request), private
`print-files` bucket (20 MB, picker types, `<user_id>/<random>/<file>`), RPCs
`submit_print_request` (validates, prices server-side, issues queue number + `TXN-` ref,
max 5 open jobs per student), `cancel_request`, `advance_request` (officer only, no skipping
steps, sets Now Serving, awards D8 points), `my_points_summary`; computed columns
`queue_ahead` / `queue_now_serving`; realtime on `requests` + `queue_counters`. 30 pgTAP tests
(69 total). App: `SupabaseRequestRepository` (upload → RPC → real ticket; all My Requests
lists from `requests`; live `changes()`), `OfficerRepository` + **Print queue** screen
(officers only, from Profile; open file via 10-minute signed URL; Start → Ready → Complete),
**View Request** screen and **Cancel** (with confirm) un-stubbed, Inbox refreshes live,
`SupabasePointsRepository` read-side (Rewards balance/history from the ledger — arrived early
from B6). `test/live/supabase_printing_live_test.dart` runs the exit scenario end to end
against the local stack.
`0005` pushed to hosted 2026-11-08.
**Open:** deploy the officer **web build** for the
desk PC (needs a hosting choice, §7.4); Home/Profile points still read the fixture (B6);
uploads left behind when a submit fails, and files of finished jobs, need a retention rule +
cleanup job (add to the privacy notice — §8.1); Q3 (semester print allowance) still open.

- Storage bucket `print-files` (private; `<user_id>/<request_id>/<file>`), size limit (e.g.
  25 MB), allowed types = current picker list.
- Migrations: `requests`, `print_jobs`, `request_events`, `queue_counters`, ref-code sequences.
- RPC `submit_print_request(file_path, options…)`: validates, recomputes price with the
  **same formula as `printing_screen.dart`** (unit = max(0.5, paper + quality + color);
  total = unit × copies), issues queue number, returns `{ref_code, queue_number, total}`.
- Client: upload → RPC → toast shows the **real** ticket.
- Inbox Active Request card + stepper: realtime from `requests` + `queue_counters`
  ("Now Serving", "N ahead").
- **Minimal officer screen** (role-gated): today's print queue, open file (signed URL),
  advance status (`queued → in_progress → ready → completed`).
- Points on completion per **D8**.
- Un-stub: **View Request** (detail screen) and **Cancel Request** (before `in_progress`).
- Officer web build deployed to static hosting (§7.4) for the desk PC.
- **Exit:** student submits on phone → officer sees it on desk PC → advances it → student's
  stepper moves live → points appear after completion.
- **Milestone: officer pilot** (proposal.pdf rollout phase 1, 40–100 officers) can start here,
  via APK + Firebase App Distribution.

### B4 — Resource requests & reservations → *objectives 2 & 4* — 🟡 on hosted (branch `backend/b4-requests`, on top of B3, not merged)
**Part 1 done (2026-11-08) — item requests:** migration `0006`:
- `inventory_categories.request_kind` / `service_id` (which categories can be requested and
  as what), `inventory_items.is_loan` / `request_icon` (borrowed vs given; which rows appear on
  the request screens).
- `request_items` (name and loan flag copied at submit; `reserved` = stock was taken).
  `requests.category_id` added and `service_id` made nullable (WiFi / SIM / Donation have no
  service).
- Seed reconciled: the School Supplies / Hygiene / Reviewer Hub screens now read the **same
  rows** as Inventory. Borrowing uses Inventory's names and stock; Reviewer Hub's six resources
  were added to the `reviewer` category next to the existing "Access" titles.
- `inventory_items_display.action` follows stock: zero → Notify Me, restocked → Borrow / Request.
- RPC `create_request(p_items)`. Kind and service come from the category, so the plan's
  `kind` / `slot_id` params were dropped; slots get their own RPC in part 2. It validates
  (1–10 lines, qty 1–10, one category, no slots / "Access" items), caps open item requests at
  5, and reserves stock atomically (row lock + `stock_available >= qty`). Untracked stock
  never runs out.
- `cancel_request` / `advance_request` keep their signatures and printing behaviour. They
  gained the item steps:
  - given: submitted → ready → completed
  - borrowed: submitted → ready → in_progress ("On loan") → completed ("Returned")
  - reject / cancel give stock back; a return gives back the borrowed lines. Completion
    points look up the earn rule by service, then by category (WiFi +8).
- 34 pgTAP tests (103 total).

The app side:
- The three carts and Inventory's Borrow / Request call `submitItems` (guest block,
  out-of-stock copy names the item, the cart stays open on failure). The lists reload live
  on stock changes.
- My Requests / View Request show items, an item stepper and "On loan". The Active Request
  card is print jobs only.
- Officer **Item requests** desk (Profile): Mark ready / Reject (confirm) / Picked up / Returned.
- `test/live/supabase_item_requests_live_test.dart` runs the **exit criterion for real**: two
  clients race for the last unit and exactly one succeeds.

**Part 2 done (2026-11-08) — reservations and watches:** migration `0007`:
- `slots` (category, optional tutoring subject, time, capacity, booked; everyone reads,
  officers write) and the view `slot_availability` (open places + next opening, future only).
- RPC `reserve_slot(category, subject?)` books the **earliest** open slot (row lock + SKIP
  LOCKED; `booked <= capacity` is a CHECK, so a slot can't be overbooked). One open
  reservation per student per service or subject. The reservation is a `requests` row in
  `approved` with `slot_id`.
- Cancel frees the place. The desk's only step is approved → completed ("Attended"), which
  earns that service's points (binding +15).
- `stock_watches` + `watch_item` for "Notify Me" and "Join Queue". Watches are recorded now;
  **B7 sends the notification** and sets `notified_at`.
- 14 pgTAP tests (117 total).

The app side:
- Inventory's slot categories and tutoring subjects show **real** availability ("FULL" until
  officers add slots) and update live.
- Item Detail's Reserve buttons book for real; the toast shows the real time. Join Queue /
  Notify Me record a watch.
- View Request shows the slot time and has **Request again** for finished item requests.
- The officer Item requests desk lists reservations ("Attended — complete").
- Tests kept lean on purpose (server rules only — user asked to save usage).

**Officers add slots** in Studio until B5 (one row per time):
`insert into slots (category_id, starts_at, ends_at, capacity) values ('printing', '2026-11-10 14:30+08', '2026-11-10 15:00+08', 4);`
— a tutoring slot also sets `item_id` (the subject's `inventory_items.id`).

**Open:**
- Push `0006`/`0007` to hosted.
- Request Support (contest) moves to the Academic Contest form work.
- The tutoring "N students waiting" note is still seed copy (could count `stock_watches`).
- An officer cancel of an item already on loan doesn't restock it (it's not on the shelf);
  fix the count in Studio if it was really returned.
- Officers can't cancel a reservation from the desk yet (B5).

- RPC `create_request(kind, items[], slot_id?)` with stock checks; stock reserved on submit,
  restored on cancel/reject; borrow kinds restore stock on return.
- Wire School Supplies (granting/borrowing), Hygiene, Reviewer Hub carts, and inventory
  actions: Borrow, Request, Reserve*, Join Queue, Request Support.
- `slots` for printing/binding/tutoring reservations.
- "Notify Me" → `stock_watch` table; notification fires when stock returns.
- My Requests tabs (§3.3) and Activity History read from `requests`.
- **One-tap repeat request**: "Request again" on history rows clones items/options.
- **Exit:** two students racing for the last item → exactly one succeeds (pgTAP test).

### B5 — Officer console — 🟡 part 1 on hosted (branch `backend/b5-console`, on top of B4, not merged)
**Part 1 done (2026-11-08):** no migration needed — the B2/B4 officer RLS policies and B1's
`set_user_role` already allow it.
- Profile → **Officer console** hub: Print queue, Item requests (incl. reservations),
  **Stock** (set available / total per item, changes reach students live), **Slots** (add
  with date, time, length, places; remove only unbooked ones), and for admins **Members &
  roles** (search by name / SR Code, set Student / Officer / Admin).
- `OfficerRepository` gained the console calls. The role route is admin-only (the server
  checks again).
- Tests kept lean: 2 pgTAP checks (only officers add slots) + one live check of the console
  queries.

**Part 2 done (2026-11-09):**
- **Events** and **FAQs** editors in the console (add / edit / hide / delete; hidden rows
  never reach students — the public queries filter `is_published`).
- **Cancel** a reservation from the desk (`cancel_request` already allowed officers).
- One pickup place in `app_config.pickup_location`, stamped on every new request by a
  trigger (tutoring keeps its own place); catalog copy renamed to "CICSSC Office".
- Console pages work on phones and the desk PC.
- `docs/OFFICER_RUNBOOK.md` written.
- **QR pickup: deferred** (decided 2026-11-09 — officers tap the button for now).

**Still open:** general approvals screen (nothing produces `submitted → approved` yet —
contest support will); `docs/HANDOVER.md`; push 0010 to hosted.

- Role-gated section (web-friendly layout): all queues, approvals (`submitted → approved/
  rejected`), inventory & stock editing, slots, events/FAQ editing, user role management
  (admin only).
- QR pickup confirmation: request QR on the student's To Receive screen; officer scans to mark
  `completed`. (Needs a scanner package — add then, not before.)
- Officer runbook written (§10) — the console is only useful if next year's officers can run it.
- **Exit:** officers run a full day without opening Supabase Studio.
- **Milestone: members rollout** (proposal.pdf phase 2) → publish to **Google Play** (D9) before
  opening to 300+ students, so updates are automatic.

### B6 — Points, rewards, referrals → *objective 5*
- **Carried from B0:** Home + Profile points balance via `PointsRepository`.
- Rewards screen reads balance/ledger/stats from `points_ledger`.
- Un-stub **Redeem**: RPC `redeem_reward` checks balance → writes negative ledger row +
  `redemptions` row (`pending`); officer fulfils manually (e.g. sends load) → `fulfilled`.
  GlobeOne conversion stays out of scope (D6), but this table is the hook for it.
- Referrals: both inviter and invitee earn points when the invitee **completes their first
  request** (per proposal.pdf Ch. 5), not on sign-up. Sign-up bonus per `earn_rules`.
- Abuse guards: one referral per invitee, no self-referral, daily earn caps if needed.
- **Exit:** ledger sums always equal displayed balance; redemption can't overdraw (pgTAP).

### B7 — Feedback, ratings, notifications → *objective 6 (part 1)*
- **Carried from B0:** `NotificationsStore` behind a `NotificationRepository`.
- Feedback submit → `feedback` row, real `FB-` ref, routed office from the seeded map;
  officers see/resolve it in the console.
- Un-stub **Rate Service** → `ratings` (1–5 + comment); flips `requests.rated`.
- Notifications: DB triggers on status change → `notifications` row (in-app, realtime).
  Push via FCM through an Edge Function (`firebase_messaging` added only in this phase).
- Profile Settings push toggle becomes real.
- **Exit:** officer marks a request `ready` → student gets a push and an in-app notification.

### B8 — Reporting & transparency dashboard → *objective 6 (part 2)*
- SQL views: transactions per service/day, pages printed, items granted/borrowed, points
  issued/redeemed, donations, average rating, NPS-style feedback score.
- Officer dashboard screen + **CSV export** (Edge Function or client-side) for Globe reports.
- **Exit:** the pilot's own metrics table (proposal.pdf Ch. 1) can be regenerated from live data,
  and the "17 unexplained transactions" gap can't happen (every request is logged).

### Later (designed for, not built in v1)
GCash top-up/split-cost/donations · One-time WiFi (OTP + Speedtest, runs on the on-site
device, talks to an Edge Function) · GlobeOne Rewards conversion (from `redemptions`) ·
offline-first submission queue · bulk/group pooling · due-date nudges for borrowed items.

---

## 6. Testing strategy

| Layer | Tool | What |
|---|---|---|
| Database | pgTAP (`supabase test db`) | RLS per table and role; every RPC's happy path + rejections; race conditions (stock, redemption) |
| Repositories | `flutter test` with a fake/local Supabase | JSON ↔ model mapping, error mapping |
| Screens | existing widget + golden tests | stay on **Fixture** repositories, offline, unchanged |
| End-to-end | manual script per phase on a real device + local stack | each phase's exit scenario |

**Manual QA & bug tracking:** GitHub Issues, labels `bug` / `backend` / `officer` / `phase:Bx`.
Each phase's exit scenario is a written checklist in its PR. Students report bugs through the
in-app Feedback screen (concern type *service*) — officers triage into Issues.

---

## 7. Infrastructure, deployment, operations

### 7.1 Environments & secrets
- **Environments:** local (`supabase start`, Docker — local dev only, no orchestration)
  → `dev` project → `prod` project. No separate staging: `dev` plays that role at this scale.
- Migrations are the only way schema changes reach dev/prod (`npx supabase db push --remote`).
- **Secrets:** app gets URL + anon key only (`--dart-define-from-file`). Service-role key,
  FCM key, and future GlobeOne/GCash secrets live in Edge Function secrets / GitHub Actions
  secrets. `env/*.json` gitignored.

### 7.2 CI/CD (GitHub Actions)
| Trigger | Jobs |
|---|---|
| Every push / PR | `flutter analyze`, `flutter test`, `supabase db reset` + `supabase test db` (local stack in CI) |
| Merge to `main` | `supabase db push` to **dev**; build web → deploy officer web (dev) |
| Tag `vX.Y.Z` | `supabase db push` to **prod** (manual approval); build signed APK/AAB; upload to App Distribution (pilot) or Play internal track (rollout); deploy officer web (prod) |

### 7.3 Backups & data retention
- **Backups:** free tier backups are limited (verify current terms). Until prod is on a paid
  tier: nightly `pg_dump` via a scheduled GitHub Action into an org-owned private store.
  Test a restore into `dev` once per term.
- **Retention:**

  | Data | Kept for | Then |
  |---|---|---|
  | Print files (Storage) | 7 days after `completed`/`cancelled` | deleted by scheduled function |
  | Requests, events, ledger, feedback | current + previous academic year | anonymised (user link removed), aggregates kept for reports |
  | Accounts inactive 2+ years | — | deactivated, personal fields cleared on request |

### 7.4 Distribution, hosting & releases (D9)
**Student app**
| Stage | Channel | Updates |
|---|---|---|
| Officer pilot (B3–B4) | Signed **APK** via **Firebase App Distribution** | Testers get notified per build; in-app update prompt |
| Members rollout (from B5) | **Google Play** (org account, needs D-U-N-S) | Automatic |
| Later | **Apple App Store** (needs Mac or cloud build, yearly fee) | Automatic |

- **In-app update check** (B1): on launch, compare app version to `app_config`.
  `< latest` → dismissible "Update available"; `< min_supported` → blocking screen with
  download link. Also shows `maintenance_message` if set.
- **Optional: Shorebird** code push for Dart-only hotfixes without reinstall (check current
  free-tier limits). Native changes (new plugins/permissions) still need a new build.
- **Versioning:** SemVer in `pubspec.yaml` (`1.4.0+14`); the build number **must increase**
  every release or Android rejects the update.
- **Signing keystore:** one keystore for the app's lifetime. Losing it = students must
  uninstall/reinstall. Stored in the org's password vault + one offline backup (D12).

**Officer web build:** Flutter web on free static hosting (Firebase Hosting / Cloudflare
Pages / Netlify — pick one). SSL automatic. Custom domain optional (e.g. `app.<org-domain>`).

**Release process:** branch → PR (CI green + phase checklist) → merge (auto-deploys dev)
→ smoke test on dev → tag → prod migration (approved) → build → distribute → bump
`app_config.latest_version` (and `min_supported_version` only when an old RPC is retired)
→ `CHANGELOG.md` entry.

### 7.5 Monitoring & logging
- **Crash/error tracking:** Sentry (`sentry_flutter`), app + web, release-tagged. Free tier.
- **Backend logs:** Supabase dashboard (API, Postgres, Auth, Edge Function logs).
- **Uptime:** free external ping on the Supabase REST health endpoint + officer web URL;
  alerts to the officers' group chat/email. Also keeps a free project from idling.
- **Business alerts** (B8): daily digest to officers — requests stuck in `queued` > 1 day,
  low stock, pending redemptions.

### 7.6 Cost
| Item | Cost | When |
|---|---|---|
| Supabase | Free (dev) → paid tier for prod (verify current price) | Prod before members rollout |
| Google Play Console | One-time fee | Before B5 milestone |
| Apple Developer | Yearly fee + Mac/cloud builds | After pilot, optional |
| Sentry, Firebase App Distribution/FCM, static hosting, GitHub Actions | Free tiers | B1 onward |
| Domain | Optional, small yearly fee | Any time |
| Print-file storage | Bounded by the 7-day retention | — |

These line items feed the Globe grant budget. Re-check every price before quoting it.

## 8. Security, privacy & compliance

### 8.1 Legal & compliance
- **Data Privacy Act of 2012 (RA 10173)** — not GDPR/CCPA. Personal data: names, SR Codes,
  sections, programs, uploaded documents, feedback text.
  - **Privacy notice** (what we collect, why, retention per §7.3, who sees it, how to request
    deletion) + **consent checkbox** at Sign Up — B1, before any real student signs up.
  - **Terms of Use**: acceptable use, print content rules, points have no cash value,
    rewards depend on the partnership continuing (proposal.pdf limitation).
  - Coordinate with **BatStateU's Data Privacy Office** / student affairs before the
    members rollout; designate a data protection contact among officers.
- **Accessibility (WCAG 2.1 AA basics):** colour contrast in both themes, `Semantics`
  labels on icon-only buttons, layouts survive 200% text scale, reduced motion (already
  supported). Check per screen during B0; officer console built to the same bar.

### 8.2 Application security
- Never trust the client for price, points, stock, status, or ref codes (CLAUDE.md rule 3).
- **Injection:** all DB access via `supabase_flutter` query builder / RPC parameters — no
  string-built SQL in app or functions (`format()` with `%L`/`%I` if dynamic SQL is ever needed).
- **XSS:** low risk in Flutter, but the officer **web** build renders student-written text
  (feedback, notes, file names) — render as plain text only, never as HTML.
- **CSRF:** not applicable (bearer-token auth, no cookies).
- **Input validation:** in the RPCs (lengths, enums, ranges, ownership) — client validation
  is UX only.
- **Uploads:** private bucket, per-user paths, size limit, extension + MIME allowlist;
  officers open via short-lived signed URLs; files deleted per retention.
- **Accounts:** strong passwords for officers; MFA for `admin`; role changes admin-only and
  logged in `request_events`-style audit table.
- **Encryption:** TLS in transit and at-rest encryption are provided by Supabase; nothing
  extra in v1.

## 9. Risks

| Risk | Mitigation |
|---|---|
| SR-Code-as-email mapping is wrong or students lack that inbox | Confirm D2 format with a real account before B1; Google sign-in doesn't depend on the mapping, so it still works; fallback: student enters their email at sign-up |
| BatStateU Workspace admin blocks third-party Google sign-in | Ask IT before B1 (§11 Q10); SR Code + password fallback keeps the app usable meanwhile |
| Google sign-in fails only on release builds | Register the **release** keystore's SHA-1 in Google Cloud, not just debug; covered by B1's exit test |
| B0 refactor touches ~28 files and breaks goldens | Do it screen by screen; goldens must stay byte-identical in fixture mode |
| Officer turnover / no one runs the console | Keep the officer flow to a few taps; document it; admin can reassign roles |
| Free-tier pause during breaks | Paid tier for prod, or a keep-alive ping |
| Points abuse (referral farming) | Points only on completed requests; caps; audit via ledger |
| Scope creep into D6 items | Each one gets its own phase and decision, after B8 |
| Old APKs calling changed RPCs | Additive-only RPC changes + `min_supported_version` gate (§3.5, §7.4) |
| Signing keystore lost | Org vault + offline backup (D12); without it, every student reinstalls |
| Students ignore APK updates | Update prompt in B1; move to Google Play before members rollout |
| Accounts tied to a graduating officer | Org-owned accounts, ≥2 admins each (D12); handover checklist (§10) |

## 10. Documentation, maintenance & handover

**Docs**
| Doc | Audience | When |
|---|---|---|
| `CLAUDE.md` | developers + Claude sessions | exists; update per phase |
| `BACKEND.md` (this) | developers | update each phase: mark ✅, record what was actually built |
| RPC header comments in `supabase/migrations/` | developers | with each RPC (= API reference) |
| `docs/OFFICER_RUNBOOK.md` | officers | B5: daily queue, approvals, stock, redemptions, what to do when X breaks |
| `docs/HANDOVER.md` | outgoing → incoming admins | B5: accounts list, keystore location, how to release, contacts |
| `CHANGELOG.md` | everyone | every release |
| Privacy notice + Terms | students | B1 |

**Maintenance & support**
- Support channel: in-app Feedback (→ officers) + officers' existing group chat; triaged into
  GitHub Issues.
- Releases: small and frequent during the pilot; changelog per release.
- **Yearly handover** (officer turnover is the biggest long-term risk): transfer admin roles
  in the app, rotate shared passwords, confirm ≥2 incoming admins on every external account,
  walk through `HANDOVER.md` and one test release.
- Semester tasks: reset print allowances (if Q3 = yes), archive/anonymise old data (§7.3),
  test a backup restore, review prices and earn rules.

## 11. Open questions

1. ~~D2 — student email format~~ — confirmed 2026-11-09: `<sr-code>@g.batstate-u.edu.ph`.
2. ~~D8 — printing points~~ — decided: flat +5 per completed print request.
3. Is printing free within a semester allocation (proposal.pdf Ch. 5) in v1? If yes, add
   `print_allowances` (per user per semester) to B3.
4. ~~First admins~~ — decided 2026-11-09: the student council's school emails; `24-01059` is the first admin. Pre-approved via `role_grants` (migration 0008, owner adds rows in Studio). The Corner's Gmail owns the Supabase project (D12).
5. ~~Pickup location~~ — decided 2026-11-09: one place, **CICSSC Office, Ground Floor, Left
   Wing** (`app_config.pickup_location`, migration 0010).
6. ~~Console device~~ — decided 2026-11-09: both phones and the desk PC.
7. Which org account owns the external services (D12)? Does the org have / can it get a
   D-U-N-S number for Google Play?
8. ~~University approval for data collection~~ — answered 2026-11-09: not required (the Privacy Notice + consent still apply, §8.1).
9. iOS: needed during the grant period, or after?
10. ~~Sign in with Google allowed?~~ — answered 2026-11-09: yes. Was: Does BatStateU IT allow third-party apps to use "Sign in with Google" on
    `@g.batstate-u.edu.ph` accounts? (Ask before B1.)

---

## Appendix — Delivery checklist coverage

The team's 16-area delivery checklist, mapped to this plan. **Fit:** ✅ applies as-is ·
🔧 adapted to this project · ❌ not needed at this scale.

| Area | Fit | Decision for aCICStance | Where |
|---|---|---|---|
| Database & Data Layer | ✅ | SQL (Postgres); migrations in repo; nightly backups; retention table | §3, §7.3 |
| API Design | 🔧 | REST (PostgREST) + RPC; additive versioning + min-version gate; keyset pagination; RPC + Auth rate limits | D10, §3.5 |
| Backend | 🔧 | No custom server: Postgres functions + Edge Functions | §2 |
| Authentication & Authorization | ✅ | Supabase Auth (not Clerk): Google sign-in locked to the school domain + SR Code/password fallback; roles student/officer/admin via RLS; SDK handles session refresh | D2, §3.4, §3.6, B1 |
| Frontend | ✅ | Existing Flutter app; repository layer; `Load<T>` states | §4 |
| Third-party Integrations | 🔧 | v1: FCM, Sentry, App Distribution. Later: GCash (not Stripe/PayPal), GlobeOne, PH SMS for WiFi OTP. No SendGrid/Twilio/Mixpanel | D6, D11 |
| Security | ✅ | Server-authoritative writes, RLS, upload controls, plain-text rendering on web | §8.2 |
| Testing | ✅ | pgTAP, repository tests, existing widget/golden tests, per-phase manual QA, GitHub Issues | §6 |
| Infrastructure & DevOps | 🔧 | GitHub Actions CI/CD; local/dev/prod; Docker for local only, no orchestration | §7.1–7.2 |
| Deployment | 🔧 | Supabase-hosted backend; APK → Play → App Store; officer web on static hosting; SSL automatic | D9, §7.4 |
| Monitoring & Logging | ✅ | Sentry, Supabase logs, uptime ping, officer digest | §7.5 |
| Scalability & Performance | ❌→🔧 | No Redis/CDN/load balancer; indexes only | D11, §3.5 |
| Legal & Compliance | 🔧 | RA 10173 (not GDPR/CCPA), privacy notice, terms, BatStateU DPO, WCAG 2.1 AA basics | §8.1 |
| Cost Management | ✅ | Line items feed the Globe grant budget | §7.6 |
| Documentation | ✅ | CLAUDE.md, BACKEND.md, RPC comments, runbook, handover, changelog | §10 |
| Maintenance & Support | ✅ | Feedback → Issues; yearly handover; semester tasks | §10 |

**Added beyond the checklist:** app distribution & update strategy, org account ownership
(D12), realtime + push, upload moderation, institutional approval, reporting to Globe (B8).
