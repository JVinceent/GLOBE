# Definitive Migration Phase Plan

## Phase 0 — Foundation, Design System, Navigation, Contracts & Test Harness

This is the most important phase.

### Build

Expo managed project with:

-  React Native 
-  React Navigation 
-  Reanimated 
-  Zustand 
-  AsyncStorage 
-  react-native-svg 
-  expo-blur 
-  EAS configuration 

### Establish the architecture

```
app/
```

  navigation/

  screens/

  components/

  theme/

  state/

  data/

  assets/

  testing/

### Establish the design system

Port the original design tokens:

-  dark theme 
-  light theme 
-  brand blue/cyan palette 
-  surfaces 
-  typography 
-  radii 
-  shadows/elevation 
-  motion/easing 
-  status colors 

The HTML already has a fairly disciplined token system and explicit dark/light variants. 

Create reusable primitives:

```
Screen
```

Card

Button

IconButton

SectionHeader

StatusPill

ServiceCard

BackButton

Stepper

Toast

EmptyState

ProfileRow

BottomTabBar

### Establish data contracts

Do **not** put mock data directly inside individual screens.

Define TypeScript models such as:

```
User
```

Service

InventoryCategory

InventoryItem

Request

Transaction

Reward

Event

Feedback

QueueTicket

Use local fixture data for now.

### Establish navigation

Define the intended navigation hierarchy before building screens.

### Establish deterministic visual testing

Reference capture:

```
Original INDEX.HTML
```

       ↓

fixed fixture/state

       ↓

Playwright

       ↓

/references/\*.png

Candidate capture:

```
Expo Web
```

       ↓

Playwright

       ↓

/candidates/\*.png

Then compare.

### Native smoke test

Do **not** wait until Phase 4 for the first native build.

Phase 0 must prove that:

-  Expo starts 
-  React Navigation works 
-  Reanimated loads 
-  blur works sufficiently 
-  fonts/assets load 
-  safe areas work 
-  light/dark theme works 
-  native development build launches 

### Phase 0 exit

We should have a technically boring but reliable shell before writing feature screens.

---

# Phase 1 — App Bootstrap & Splash

### Scope

Migrate:

-  phone/app shell 
-  splash screen 
-  app startup state 
-  status-bar treatment 
-  initial routing decision 

The original has a dedicated splash screen with a branded blue icon tile and the shared phone-frame presentation. 

### Validate

-  startup 
-  splash timing/transition 
-  theme 
-  safe areas 
-  initial route 

---

# Phase 2 — Authentication

### Scope

Migrate:

-  Login 
-  Sign Up 
-  Guest 
-  password visibility 
-  validation 
-  referral field 
-  forgot-password behavior 
-  local demo user state 

The original authentication includes SR Code, password validation, duplicate-profile handling, referral input, guest mode, and post-auth onboarding. 

### Important

Do **not** pretend this is real authentication.

For front-end phase:

```
local fixture authentication
```

Later backend phase:

```
real authentication service
```

---

# Phase 3 — Onboarding

### Scope

Migrate the three onboarding slides:

1.  queue/line problem 
2.  services in one place 
3.  points/rewards 

The source explicitly contains three onboarding slides and their corresponding actions. 

### Validate

-  Next 
-  Skip 
-  final transition 
-  animation 
-  reduced motion 

---

# Phase 4 — Home Shell

This is the first major product phase.

### Scope

Migrate:

-  Home header/top strip 
-  aCICSt Points card 
-  rewards preview 
-  Quick Access 
-  Services carousel 
-  service pagination dots 
-  Check This Out/events module 
-  bottom navigation 
-  Home animations 

The Home is not simply a landing page; its interactions route into Inventory, Rewards, FAQs, services, and events. 

### Validate

-  scroll behavior 
-  horizontal service carousel 
-  active dot 
-  service entry points 
-  Quick Access routing 
-  bottom tabs 
-  dark/light rendering 

### Native checkpoint

**Yes.**

---

# Phase 5 — Notifications, Queue & Transaction History

### Scope

Migrate:

-  Now Serving 
-  queue information 
-  progress tracker 
-  transaction history 
-  Show All / Show Less behavior 
-  status states 

The prototype explicitly models transaction records with completed, queued, and pending states. 

### Important challenge

This phase should preserve the current **front-end simulation**.

Do not invent a live queue backend.

Use fixture data like:

```
queueTicket
```

queuePosition

requestStatus

transactions[]

### Validate

-  progress states 
-  transaction expansion 
-  empty/error states 
-  tab navigation 

# Phase 6 — Rewards

### Scope

Migrate:

-  points balance 
-  reward preview 
-  reward statistics 
-  redeemable rewards 
-  how-to-earn rules 
-  points history 
-  redemption states 

The prototype currently defines reward options and point-earning rules, but its actual redemption action is still a stub. 

### Critical distinction

The migration should reproduce the existing prototype behavior.

It should **not silently turn the current redemption stub into a real transaction system**.

We can design the proper redemption architecture now, but the UI behavior should remain explicitly marked as prototype behavior until you authorize expanding it.

---

# Phase 7 — Profile, Settings, Theme & Feedback Entry

### Scope

Migrate:

-  profile identity 
-  avatar 
-  shortcuts 
-  referral 
-  rewards shortcut 
-  history shortcut 
-  settings 
-  dark/light toggle 
-  logout 
-  Feedback & Referral entry point 

The current prototype dynamically updates the profile based on the current user and supports the theme toggle and logout.  

### Native checkpoint

**Yes.**

---

# Phase 8 — Services Directory

### Scope

Migrate:

-  All Services 
-  service list 
-  service icon treatments 
-  service descriptions 
-  service routing 
-  back navigation 

The directory deliberately exists as a full list rather than another carousel. 

### Critical behavior

A service opened from the carousel and the same service opened from the directory should resolve to the same destination. The original explicitly implements this shared behavior. 

---

# Phase 9 — Inventory Root

### Scope

Migrate:

-  Inventory screen 
-  category list 
-  availability states 
-  category status 
-  informational/support categories 
-  inventory navigation 

The source defines inventory categories and explicitly distinguishes `items`, `slots`, `application`, and `links` as different inventory kinds. 

### Validate

Every category must render correctly for:

-  available 
-  low stock 
-  unavailable 
-  informational 

The shared status model is already explicit in the source. 

---

# Phase 10 — Inventory Category & Item Detail

This should be one migration slice because it represents one coherent journey:

```
Inventory
```

   ↓

Category

   ↓

Item/Slot Detail

   ↓

Action

### Category Detail

Must support:

-  item categories 
-  slots 
-  application/capacity 
-  informational links 
-  category-specific content 

### Item Detail

Must support:

-  status 
-  quantity/slot information 
-  queue 
-  next availability 
-  informational text 
-  CTA 
-  unavailable explanation 

The original item-detail flow explicitly changes its presentation based on item state and category type. 

### Actions

Preserve the existing actions:

-  Borrow 
-  Request 
-  Reserve 
-  Join Queue 
-  Notify Me 
-  Request Support 

The current implementation maps those actions to prototype toast behavior. 

### Native checkpoint

**Yes.**

# Phase 11 — Free Printing

This deserves its own phase because it is the most complicated individual service workflow.

### Scope

-  Printing hero 
-  file picker/upload UI 
-  paper type 
-  color 
-  quality 
-  page arrangement 
-  page selection 
-  custom pages 
-  copies 
-  settings editor 
-  summary 
-  total calculation 
-  points calculation 
-  submit 
-  success/error states 

The source includes the actual pricing calculation and copy limits, not merely visual controls. 

### Important

Front-end first means:

```
local file selection
```

local price calculation

local simulated submission

not backend printing.

---

# Phase 12 — School Supplies

### Scope

One complete journey:

```
School Supplies
```

    ↓

Granting / Borrowing

    ↓

Inventory list

    ↓

Quantity

    ↓

Add Item

    ↓

Selected Items

    ↓

Edit/remove

    ↓

Continue

The source explicitly supports two modes and separate quantities/selected-item state.  

### Validate

-  granting mode 
-  borrowing mode 
-  low stock 
-  out of stock 
-  quantity boundaries 
-  add/remove 
-  cart 
-  submit 
-  return path 

---

# Phase 13 — Hygiene Essentials & Reviewer Hub

These belong together architecturally because both are compact item-selection/request flows.

### Hygiene

Support:

-  available 
-  low stock 
-  out of stock 
-  quantity 
-  Add Item 
-  cart 
-  request 
-  two possible entry points 

The source explicitly notes that Hygiene can be entered from Home **or** Inventory and remembers where to return. 

### Reviewer Hub

Support:

-  physical reviewer borrowing 
-  digital access/receive 
-  quantity 
-  availability 
-  cart 
-  request 
-  two entry points 

The source explicitly gives different action verbs for physical and digital resources. 

And it implements the selected-item/request behavior. 

### Why combined?

Not because they are the same feature, but because they exercise the same reusable **resource-request component system**.

---

# Phase 14 — Academic Contest Support & DRRM Assistance

These should remain a distinct phase because both are **not standard inventory carts**.

### Academic Contest Support

The original explicitly says this is intentionally:

-  informational 
-  no quantity 
-  no cart 
-  no tracking 
-  one request action 

Do not accidentally turn it into another inventory workflow.

### DRRM

Support:

-  emergency assistance CTA 
-  immediate-assistance notice 
-  quick actions 
-  emergency resource grid 
-  back navigation 

The source explicitly makes DRRM “action-first.” 

Also important:

The three DRRM quick actions currently lead to “this screen isn’t built yet” behavior. 

**Do not invent those screens during migration.**

Preserve the stub behavior unless the scope is later expanded.

---

# Phase 15 — FAQs & Events

These can be combined as supporting-content journeys.

## FAQs

Migrate:

-  FAQ list 
-  accordion expand/collapse 
-  answer content 
-  back navigation 

The actual FAQ content and routing are defined in the prototype. 

## Events

Migrate:

-  Check This Out row 
-  Events List 
-  Event Detail 
-  event data 
-  event navigation 

The prototype explicitly supports Home → Event Detail and All Events → Event Detail with different return behavior. 

---

# Phase 16 — Feedback & Referral + Full Regression

### Feedback

Migrate:

-  concern type 
-  dynamic routing message 
-  description 
-  validation 
-  submission 
-  reference number 
-  return to Profile 

The original actually routes concern types to different CICS offices and validates required fields. 

### Then do the full application regression

Test:

```
Auth
```

→ Onboarding

→ Home

→ Services

→ Inventory

→ Detail

→ Request

→ Notifications

→ Rewards

→ Profile

→ Feedback

→ Events

→ Theme

→ Logout

### Native checkpoint

**Yes — final full review.**

# What this corrected plan now covers

This is the important part.

| Original capability/viewCovered |          |
| ------------------------------- | -------- |
| Splash                          | Phase 1  |
| Auth                            | Phase 2  |
| Onboarding                      | Phase 3  |
| Home                            | Phase 4  |
| Bottom navigation               | Phase 4  |
| Notifications / Queue           | Phase 5  |
| Transaction history             | Phase 5  |
| Rewards                         | Phase 6  |
| Profile                         | Phase 7  |
| Theme toggle                    | Phase 7  |
| Feedback                        | Phase 16 |
| Services Directory              | Phase 8  |
| Inventory                       | Phase 9  |
| Category Detail                 | Phase 10 |
| Item/Slot Detail                | Phase 10 |
| Free Printing                   | Phase 11 |
| School Supplies                 | Phase 12 |
| Hygiene                         | Phase 13 |
| Reviewer Hub                    | Phase 13 |
| Academic Contest Support        | Phase 14 |
| DRRM                            | Phase 14 |
| FAQs                            | Phase 15 |
| Events List                     | Phase 15 |
| Event Detail                    | Phase 15 |
| Full regression                 | Phase 16 |

So **yes, every actual implemented view and meaningful flow identified in the source is now accounted for.**

---

# One important correction to our earlier understanding

We should not describe every service mentioned in the marketing copy as an implemented feature.

The prototype contains some deliberate placeholders. For example, the generic inventory action mapping includes an `Access` action that explicitly says its screen is not built, and DRRM's quick actions similarly use placeholder behavior.  

Likewise, the Rewards screen's actual redemption action is currently a stub. 

That means our migration rule should be:

> **Migrate what exists; preserve explicit stubs; do not invent missing functionality.**

That rule is essential for avoiding hallucination and scope creep.

---

# The execution model for every phase

Every one of these phases goes through the same Claude Code loop:

```text
1. Read MIGRATION_SPEC.md
```

2\. Read the current phase specification

3\. Inspect existing Expo implementation

4\. Inspect original reference behavior

5\. Implement ONLY current phase

6\. Run Expo Web

7\. Capture deterministic screenshot

8\. Compare against reference

9\. Diagnose diff

10\. Fix only the identified issue

11\. Repeat up to 5 iterations

12\. Run behavior checks

13\. Run regression checks against completed phases

14\. Commit the migration slice

15\. Stop

And Claude must **not automatically advance to the next phase**.

---

# Definition of Done — revised

A phase is complete only when all are true:

### Visual

-  reference screenshot captured from original 
-  candidate screenshot captured from Expo Web 
-  global visual regression acceptable 
-  important regions individually acceptable 
-  colors/radii/type/spacing use the token system 
-  no unexplained major visual discrepancy 

### Functional

-  all specified interactions work 
-  navigation forward works 
-  navigation back works 
-  system back behavior works where applicable 
-  state changes behave correctly 
-  empty/unavailable/error states work 
-  current prototype stubs remain stubs where specified 

### Technical

-  no console errors 
-  no unexpected warnings 
-  no duplicated shared components 
-  no screen-specific hardcoded theme values 
-  no regression to completed phases 

### Native

At designated checkpoint phases:

-  development build launches 
-  safe area verified 
-  fonts verified 
-  blur verified 
-  navigation verified 
-  interaction/press feedback verified 
-  native-only differences documented 

---

# Native checkpoint schedule

I would now lock this as:

**Phase 0** — mandatory native smoke test
 **Phase 4** — Home
 **Phase 7** — Profile/settings
 **Phase 10** — Inventory/detail
 **Phase 16** — full application

This is better than waiting until Phase 4 for the first native build because Phase 0 contains the native architectural dependencies that could otherwise invalidate everything built afterward.

---

# Final architecture of the migration

The entire project should therefore follow:

```text
                    INDEX.HTML
```

                       │

                       ▼

              MIGRATION\_SPEC.md

                       │

           ┌───────────┴───────────┐

           ▼                       ▼

     Reference Capture       Domain Contracts

           │                       │

           ▼                       ▼

     Playwright PNGs          Local Fixtures

           │                       │

           └───────────┬───────────┘

                       ▼

                 Expo Foundation

                       │

       ┌───────────────┼────────────────┐

       ▼               ▼                ▼

   Design System    Navigation       Zustand

       │               │                │

       └───────────────┼────────────────┘

                       ▼

                Phase-by-Phase

                 Migration Loop

                       │

              ┌────────┴────────┐

              ▼                 ▼

          Expo Web          Native Checkpoint

              │                 │

              ▼                 ▼

       Visual Regression    Platform Validation

              │                 │

              └────────┬────────┘

                       ▼

                  Phase Commit

                       │

                       ▼

                   Next Phase

This is the version I would now consider **properly designed and safe enough to turn into** **`MIGRATION_SPEC.md`** **and the Claude Code phase prompts**.

Most importantly, I am not assuming that the source has backend functionality that it does not have. The current HTML is explicitly a prototype with local/demo behavior in several places, and the migration plan preserves that boundary rather than pretending those pieces are production-ready. 

The next logical artifact is the **actual** **`MIGRATION_SPEC.md`**, which should become the single source of truth Claude Code reads before every phase.
