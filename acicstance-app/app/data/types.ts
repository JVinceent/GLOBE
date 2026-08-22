import type { ImageSourcePropType } from 'react-native';

/**
 * Domain data contracts for the migration. These describe the SHAPE of prototype data
 * only — nothing here implies a real backend. Every value currently comes from local
 * fixtures under `app/data/fixtures`, mirroring the arrays/objects hardcoded in
 * INDEX.HTML (`services`, `inventoryCategories`, `events`, `redeemOptions`, etc).
 *
 * Do not put mock data directly in screens — import fixtures, which satisfy these types.
 */

// ---------------------------------------------------------------------------
// User / Auth (Phase 2 — local fixture authentication only, see studentProfiles
// in INDEX.HTML: an in-memory dictionary keyed by SR Code, no persistence)
// ---------------------------------------------------------------------------

export interface User {
  name: string;
  /** Student Register code, e.g. "21-00000". Absent for guest sessions. */
  sr?: string;
  section?: string;
  program?: string;
  referral?: string;
  guest?: boolean;
}

/** Local-only demo credential record — never a real auth system (see Migration.md Phase 2). */
export interface DemoCredential {
  sr: string;
  password: string;
}

// ---------------------------------------------------------------------------
// Status pill — the shared availability/status model used by inventory, tx
// history, and elsewhere (.inv-status / .tx-status in the source)
// ---------------------------------------------------------------------------

export type StatusType = 'positive' | 'attention' | 'unavailable' | 'informational';

export interface StatusPillData {
  label: string;
  type: StatusType;
}

// ---------------------------------------------------------------------------
// Services (Home carousel + All Services directory — Phase 4 / Phase 8).
// A service opened from either entry point must resolve to the same route.
// ---------------------------------------------------------------------------

export type ServiceRoute =
  | 'printing'
  | 'schoolSupplies'
  | 'hygiene'
  | 'reviewerHub'
  | 'academicContest'
  | 'drrm';

export interface Service {
  /** stable slug, independent of array position */
  id: string;
  name: string;
  desc: string;
  /**
   * Destination screen key. `openServiceByIndex()` in the source maps carousel
   * position 0,1,2,3,5,6 to a real screen and leaves position 4 (Student-to-Student
   * Tutoring) unmapped — tapping it just shows "this screen isn't built yet.".
   * `route` is therefore undefined for that one entry; DO NOT invent a destination
   * for it. The same `route` value must be used from both the Home carousel and the
   * All Services directory (Phase 8's shared-destination requirement).
   */
  route?: ServiceRoute;
  /** hex pair for the dark-mode card gradient wash (--service-dark-1/2) */
  gradDark: [string, string];
  /** hex pair for the light-mode card gradient wash (--service-light-1/2) */
  gradLight: [string, string];
  /** hex pair for the icon tile gradient (--service-icon-grad equivalent) */
  iconGrad: [string, string];
  /** true for the one photo-backed hero card (Free Printing) */
  hasPhoto?: boolean;
  /**
   * The source embeds this photo as an inline base64 data URI with no standalone
   * file in the repo, so it could not be extracted during migration (documented
   * limitation — see fixtures/services.ts). `ServiceCard` degrades gracefully to
   * gradient-only when this is absent; supply a real asset in a later phase.
   */
  image?: ImageSourcePropType;
}

// ---------------------------------------------------------------------------
// Inventory (Phase 9 / 10). `kind` distinguishes four different presentations
// that the ORIGINAL explicitly renders differently — do not collapse them.
// ---------------------------------------------------------------------------

export type InventoryKind = 'items' | 'slots' | 'application' | 'links';

/**
 * Action verbs the original maps to a prototype toast (invPerformAction in
 * INDEX.HTML). 'Access' is an explicit stub — its destination screen does not
 * exist in the source and must NOT be invented during migration.
 */
export type InventoryAction =
  | 'Borrow'
  | 'Request'
  | 'Reserve'
  | 'Reserve Printing Slot'
  | 'Reserve Binding Slot'
  | 'Reserve Tutoring Slot'
  | 'Join Queue'
  | 'Notify Me'
  | 'Request Support'
  | 'Receive'
  | 'Access';

export interface InventoryItem {
  name: string;
  sub?: string;
  status: StatusPillData;
  /** next restock/availability date string, e.g. "Aug 28" */
  next?: string;
  /** queue-length note shown instead of `next` when relevant, e.g. "6 students waiting" */
  queue?: string;
  action: InventoryAction;
  info: string;
}

export interface InventorySummary {
  title: string;
  status: StatusPillData;
  sub: string;
  action: InventoryAction;
  info: string;
}

export interface InventoryLink {
  label: string;
  sub: string;
  action: 'submit' | 'referral' | 'track';
}

export interface InventoryCategory {
  id: string;
  name: string;
  /** icon key into the shared inventory icon set (INV_ICON in the source) */
  icon: string;
  status: StatusPillData;
  kind: InventoryKind;
  blurb: string;
  /** true for the one community-donated category (Donation Drive) */
  donated?: boolean;
  items?: InventoryItem[];
  materials?: InventoryItem[];
  slots?: InventoryItem[];
  summary?: InventorySummary;
  links?: InventoryLink[];
}

// ---------------------------------------------------------------------------
// Requests — the generic shape of a prototype-simulated borrow/request/reserve
// action (what invPerformAction() would log if the prototype persisted state).
// Front-end only: submitting one never talks to a backend (Migration.md Phase 10/11/12).
// ---------------------------------------------------------------------------

export type RequestStatus = 'completed' | 'queue' | 'pending';

export interface RequestRecord {
  id: string;
  itemName: string;
  categoryId?: string;
  action: InventoryAction;
  status: RequestStatus;
  createdAt: string;
}

// ---------------------------------------------------------------------------
// Transactions (Phase 5 — Notifications / Transaction History)
// ---------------------------------------------------------------------------

export interface Transaction {
  id: string;
  name: string;
  date: string;
  pts: string;
  status: RequestStatus;
  label: string;
}

/** "Now Serving" queue ticket + progress tracker (Phase 5) */
export type QueueStageState = 'done' | 'active' | 'pending';

export interface QueueStage {
  label: string;
  state: QueueStageState;
}

export interface QueueTicket {
  nowServingNumber: string;
  myTicketNumber: string;
  aheadCount: number;
  waitMinutesLabel: string;
  stages: QueueStage[];
}

// ---------------------------------------------------------------------------
// Rewards (Phase 6). Redemption is an explicit prototype stub — see
// invPerformAction-equivalent showToast('... this screen isn't built yet.').
// ---------------------------------------------------------------------------

export interface Reward {
  id: string;
  name: string;
  costPts: number;
}

export interface EarnRule {
  id: string;
  name: string;
  pts: string;
}

export interface PointsHistoryEntry {
  id: string;
  name: string;
  sub: string;
  delta: string;
  positive: boolean;
}

// ---------------------------------------------------------------------------
// Events (Phase 15 — "Check This Out" + Events List/Detail)
// ---------------------------------------------------------------------------

export interface EventItem {
  id: string;
  badge: string;
  name: string;
  desc: string;
  date: string;
  time: string;
  location: string;
  /** local `require()`'d asset module (see app/assets/events) */
  image?: ImageSourcePropType;
}

// ---------------------------------------------------------------------------
// FAQs (Phase 15)
// ---------------------------------------------------------------------------

export interface FaqEntry {
  id: string;
  q: string;
  a: string;
}

// ---------------------------------------------------------------------------
// Feedback & Referral (Phase 16). Concern type routes to a CICS office —
// see concernOffices in the source.
// ---------------------------------------------------------------------------

export type ConcernType = 'service' | 'drrm' | 'facility' | 'other';

export interface ConcernTypeOption {
  value: ConcernType;
  label: string;
  officeLabel: string;
}

export interface FeedbackSubmission {
  type: ConcernType;
  description: string;
  contact?: string;
  referenceNumber: string;
}

// ---------------------------------------------------------------------------
// Free Printing (Phase 11). Ported from `paperTypes`/`qualities`/`arrangements`/
// `colorTypes`/`pagesOptions` in INDEX.HTML (~line 2174-2196) — every tile grid
// in the print settings editor renders one of these arrays via the same
// generic `renderTileGrid()` template, keyed only by `name` for display.
// Front-end only: file selection, price/points math, and submission are all
// local — there is no backend printing service (Migration.md Phase 11).
// ---------------------------------------------------------------------------

export interface PrintTileOption {
  name: string;
}

/** `rate` is the base ₱/page price for this paper size. */
export interface PrintPaperType extends PrintTileOption {
  size: string;
  rate: number;
}

/** `add` is a ₱/page price delta applied on top of the paper's base rate
 * (can be negative, e.g. Draft quality, Black & White). */
export interface PrintPriceModifier extends PrintTileOption {
  add: number;
}

// ---------------------------------------------------------------------------
// School Supplies (Phase 12). Two independent modes — Granting (give away,
// no return) and Borrowing (loan, returned after use) — each with its own
// item list, per-item quantity, and cart, ported from `ssGrantingItems`/
// `ssBorrowingItems`/`ssQty`/`ssAdded` (INDEX.HTML ~line 2351-2374). Switching
// modes never clears the other mode's in-progress cart.
// ---------------------------------------------------------------------------

export type SchoolSuppliesMode = 'granting' | 'borrowing';

export interface SchoolSupplyItem {
  name: string;
  /** icon key into the shared School Supplies icon set (SS_ICON in the source) */
  icon: string;
  /** units currently available; 0 = out of stock */
  avail: number;
}

// ---------------------------------------------------------------------------
// Resource Request (Phase 13). The shared "compact item-selection/request"
// list+cart system reused by Hygiene Essentials Granting and Reviewer Hub —
// structurally identical to School Supplies' single-mode item list (ssItems/
// ssQty/ssAdded vs hgItems/hgQty/hgAdded vs rhItems/rhQty/rhAdded in the
// source), generalized here since this phase explicitly builds it to be
// shared by two screens at once (Migration.md's "why combined" for Phase 13:
// "they exercise the same reusable resource-request component system").
// ---------------------------------------------------------------------------

export interface ResourceItem {
  name: string;
  /** icon key into the shared resource-request icon set (SS_ICON in the source) */
  icon: string;
  /** units currently available; 0 = out of stock */
  avail: number;
  /** CTA verb shown before adding; defaults to 'Add Item' (School Supplies/
   * Hygiene style) when omitted. Reviewer Hub overrides per-item ('Borrow'
   * for physical materials, 'Receive' for the digital lecture-access item). */
  action?: string;
  /** label shown once added; defaults to '✓ Added' when omitted. */
  addedLabel?: string;
}

// ---------------------------------------------------------------------------
// Academic Contest Support (Phase 14). Explicitly informational per
// Migration.md: no quantity, no cart, no tracking — a static list plus one
// request action, deliberately NOT another inventory workflow.
// ---------------------------------------------------------------------------

export interface SupportItem {
  name: string;
  desc: string;
  /** icon key into the shared support/DRRM icon set (SS_ICON in the source) */
  icon: string;
}

// ---------------------------------------------------------------------------
// DRRM-Related Assistance (Phase 14). "Action-first": the emergency CTA and
// notice render above everything else; Quick Actions are explicit prototype
// stubs (toast only, no destination screens); the resource grid is a plain
// reference list, not another cart.
// ---------------------------------------------------------------------------

export interface QuickActionItem {
  label: string;
  icon: string;
}

export interface DrrmResourceItem {
  name: string;
  icon: string;
}
