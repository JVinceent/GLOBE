#!/usr/bin/env node
// Reference capture: Original INDEX.HTML -> fixed fixture/state -> Playwright -> /references/*.png
//
// Phase 0 establishes this pipeline; it does not by itself produce a pixel-perfect
// design QA gate (there is no migrated feature UI yet to meaningfully compare
// against — every route in the Expo app is still PlaceholderScreen-backed). It
// exists so every later phase can run the SAME two scripts and get a real diff
// the moment a screen is migrated.
import { chromium } from '@playwright/test';
import { fileURLToPath, pathToFileURL } from 'node:url';
import path from 'node:path';
import fs from 'node:fs';
import { VIEWPORT } from './shared.mjs';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const repoRoot = path.resolve(__dirname, '../../../../');
const indexHtmlPath = path.join(repoRoot, 'INDEX.HTML');
const outDir = path.resolve(__dirname, '../references');

async function main() {
  if (!fs.existsSync(indexHtmlPath)) {
    console.error(`Reference source not found: ${indexHtmlPath}`);
    process.exit(1);
  }
  fs.mkdirSync(outDir, { recursive: true });

  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 900, height: 1000 } });

  // Deterministic fixture: force reduced motion so timers/tweens don't race the
  // screenshot, matching the source's own `@media (prefers-reduced-motion:
  // reduce)` fast-path (it kills GSAP animation duration outright).
  await page.emulateMedia({ reducedMotion: 'reduce' });

  await page.goto(pathToFileURL(indexHtmlPath).href, { waitUntil: 'load' });

  const frame = page.locator('#phoneFrame');
  await frame.waitFor({ state: 'visible', timeout: 10000 });

  // State 1: splash (as-loaded, before the 3s auto-dismiss timer fires).
  await page.waitForTimeout(150);
  await frame.screenshot({ path: path.join(outDir, 'splash.png') });

  // State 2: auth (after the source's splash auto-dismiss — 3s timer, +margin).
  await page.waitForTimeout(3300);
  await frame.screenshot({ path: path.join(outDir, 'auth.png') });

  // States 3-5: onboarding slides 0/1/2, reached via Guest (enterOnboarding()'s
  // reduced-motion hand-off is a 100ms setTimeout — matches the emulated
  // reducedMotion above).
  await page.locator('#guestBtn').click();
  await page.waitForTimeout(250);
  await frame.screenshot({ path: path.join(outDir, 'onboarding-0.png') });

  await page.locator('#obNext').click();
  await page.waitForTimeout(100);
  await frame.screenshot({ path: path.join(outDir, 'onboarding-1.png') });

  await page.locator('#obNext').click();
  await page.waitForTimeout(100);
  await frame.screenshot({ path: path.join(outDir, 'onboarding-2.png') });

  // State 6: home (Get Started on the last slide -> enterHome(), no delay).
  await page.locator('#obNext').click();
  await page.waitForTimeout(200);
  await frame.screenshot({ path: path.join(outDir, 'home.png') });

  // State 7: notifications/inbox (Now Serving + progress tracker + tx history).
  await page.locator('#navInbox').click();
  await page.waitForTimeout(200);
  await frame.screenshot({ path: path.join(outDir, 'inbox.png') });

  // State 8: notifications with Transaction History expanded ("View all").
  await page.locator('#txToggle').click();
  await page.waitForTimeout(150);
  await frame.screenshot({ path: path.join(outDir, 'inbox-expanded.png') });

  // State 9: rewards (balance, stats, redeem grid, how-to-earn, points ledger).
  await page.locator('#navRewards').click();
  await page.waitForTimeout(200);
  await frame.screenshot({ path: path.join(outDir, 'rewards.png') });

  // State 10: profile (guest identity, shortcuts, settings incl. dark-mode toggle).
  await page.locator('#navProfile').click();
  await page.waitForTimeout(200);
  await frame.screenshot({ path: path.join(outDir, 'profile.png') });

  // State 11: All Services directory, reached from Home's "View More Services".
  await page.locator('#navHome').click();
  await page.waitForTimeout(150);
  await page.locator('#viewMoreServicesBtn').click();
  await page.waitForTimeout(200);
  await frame.screenshot({ path: path.join(outDir, 'services-directory.png') });

  // State 12: Inventory root, reached from Home's Quick Access "Inventory" tile.
  // (Close the still-open Services Directory via its own back button first —
  // it's a `.feedback-content` overlay independent of `showShellView()`, so
  // jumping straight to `#navHome` while it's still `.active` would leave it
  // visually stacked on top, not a real reachable state.)
  await page.locator('#servicesDirectoryBack').click();
  await page.waitForTimeout(150);
  await page.locator('#qaInventoryBtn').click();
  await page.waitForTimeout(200);
  await frame.screenshot({ path: path.join(outDir, 'inventory.png') });

  // State 13: Category Detail — WiFi (kind:'items'), the first row in the list.
  await frame.locator('.inv-cat-row').first().click();
  await page.waitForTimeout(200);
  await frame.screenshot({ path: path.join(outDir, 'category-detail.png') });

  // State 14: Item Detail — the second item card (Globe 5G Connectivity
  // Voucher, status.type 'unavailable' -> exercises the unavailable-note banner).
  await frame.locator('.inv-item-card').nth(1).click();
  await page.waitForTimeout(200);
  await frame.screenshot({ path: path.join(outDir, 'item-detail.png') });

  // State 15: Free Printing, reached via the first Home carousel card.
  await page.locator('#itemDetailBack').click();
  await page.waitForTimeout(150);
  await page.locator('#categoryDetailBack').click();
  await page.waitForTimeout(150);
  await page.locator('#inventoryBack').click();
  await page.waitForTimeout(150);
  await frame.locator('.service-card').first().click();
  await page.waitForTimeout(200);
  await frame.screenshot({ path: path.join(outDir, 'printing.png') });

  // State 16: Free Printing with the settings editor expanded.
  await page.locator('#printEditBtn').click();
  await page.waitForTimeout(450); // matches the editor's own max-height transition
  await frame.screenshot({ path: path.join(outDir, 'printing-editor.png') });

  // State 17: School Supplies, reached via the second Home carousel card
  // (openServiceByIndex i===1 -> openSchoolSupplies(), ~line 1889).
  await page.locator('#printBack').click();
  await page.waitForTimeout(150);
  await frame.locator('.service-card').nth(1).click();
  await page.waitForTimeout(200);
  await frame.screenshot({ path: path.join(outDir, 'school-supplies.png') });

  // State 18: School Supplies with an item added to the cart (Selected Items
  // card populated, replacing the empty-state note). Scoped to this view's
  // own container — every "compact item-selection" view shares the same
  // `.ss-add-btn`/`.ss-item-row` classes and all coexist in the DOM at once
  // (only toggled via `.active`, never removed), so an unscoped `.first()`/
  // `.last()` can silently resolve to a DIFFERENT, currently-inactive view's
  // (possibly already-added, and therefore invisible) button instead.
  await page.locator('#schoolSuppliesView .ss-add-btn').first().click();
  await page.waitForTimeout(150);
  await frame.screenshot({ path: path.join(outDir, 'school-supplies-cart.png') });

  // State 19: Hygiene Essentials Granting, reached via the third Home
  // carousel card (openServiceByIndex i===2 -> openHygieneGranting(true), ~line 1890).
  await page.locator('#schoolSuppliesBack').click();
  await page.waitForTimeout(150);
  await frame.locator('.service-card').nth(2).click();
  await page.waitForTimeout(200);
  await frame.screenshot({ path: path.join(outDir, 'hygiene.png') });

  // State 20: Hygiene with an item added to the cart.
  await page.locator('#hygieneGrantingView .ss-add-btn').first().click();
  await page.waitForTimeout(150);
  await frame.screenshot({ path: path.join(outDir, 'hygiene-cart.png') });

  // State 21: Reviewer Hub, reached via the fourth Home carousel card
  // (openServiceByIndex i===3 -> openReviewerHub(true), ~line 1891).
  await page.locator('#hygieneGrantingBack').click();
  await page.waitForTimeout(150);
  await frame.locator('.service-card').nth(3).click();
  await page.waitForTimeout(200);
  await frame.screenshot({ path: path.join(outDir, 'reviewer-hub.png') });

  // State 22: Reviewer Hub with the digital item added to the cart (exercises
  // the non-default 'Receive'/'✓ Received' verb pair).
  await page.locator('#reviewerHubView .ss-add-btn').last().click();
  await page.waitForTimeout(150);
  await frame.screenshot({ path: path.join(outDir, 'reviewer-hub-cart.png') });

  // State 23: Academic Contest Support, reached via the sixth Home carousel
  // card (openServiceByIndex i===5 -> openAcademicContest(true), ~line 1892).
  // Purely informational — no cart, no "added" state to exercise here.
  await page.locator('#reviewerHubBack').click();
  await page.waitForTimeout(150);
  await frame.locator('.service-card').nth(5).click();
  await page.waitForTimeout(200);
  await frame.screenshot({ path: path.join(outDir, 'academic-contest.png') });

  // State 24: DRRM-Related Assistance, reached via the seventh Home carousel
  // card (openServiceByIndex i===6 -> openDrrm(true), ~line 1893).
  await page.locator('#academicContestBack').click();
  await page.waitForTimeout(150);
  await frame.locator('.service-card').nth(6).click();
  await page.waitForTimeout(200);
  await frame.screenshot({ path: path.join(outDir, 'drrm.png') });

  // State 25: FAQs, reached via Home's Quick Access "FAQs" tile.
  await page.locator('#drrmBack').click();
  await page.waitForTimeout(150);
  await page.locator('#qaFaqsBtn').click();
  await page.waitForTimeout(200);
  await frame.screenshot({ path: path.join(outDir, 'faqs.png') });

  // State 26: FAQs with the first question expanded.
  await frame.locator('.faq-q').first().click();
  await page.waitForTimeout(350); // matches the answer's own max-height transition
  await frame.screenshot({ path: path.join(outDir, 'faqs-expanded.png') });

  // State 27: All Events, reached via Home's "Check This Out" -> "View More".
  await page.locator('#faqsBack').click();
  await page.waitForTimeout(150);
  await page.locator('#eventsViewMoreBtn').click();
  await page.waitForTimeout(200);
  await frame.screenshot({ path: path.join(outDir, 'events-list.png') });

  // State 28: Event Detail, reached from All Events (fromList: true —
  // closes back to this list, not Home).
  await frame.locator('#eventsListBody .event-card').first().click();
  await page.waitForTimeout(200);
  await frame.screenshot({ path: path.join(outDir, 'event-detail.png') });

  await browser.close();
  console.log(`Reference captures written to ${outDir}`);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
