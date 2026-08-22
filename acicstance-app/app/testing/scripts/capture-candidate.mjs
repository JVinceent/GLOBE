#!/usr/bin/env node
// Candidate capture: Expo Web -> Playwright -> /candidates/*.png
//
// Still no `linking` config (nothing to deep-link to for the routes that
// remain PlaceholderScreens), so this walks the real flow that exists so far
// by waiting on the document title (NavigationContainer sets it to the
// focused route's name) and text-based taps: Splash -> (auto hand-off) ->
// Auth -> Guest -> Onboarding (all 3 slides). Extend this as later phases
// add more real, reachable screens.
import { chromium } from '@playwright/test';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
import fs from 'node:fs';
import { VIEWPORT, DEFAULT_CANDIDATE_URL } from './shared.mjs';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const outDir = path.resolve(__dirname, '../candidates');
const url = process.env.CANDIDATE_URL || DEFAULT_CANDIDATE_URL;

async function main() {
  fs.mkdirSync(outDir, { recursive: true });

  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: VIEWPORT });
  await page.emulateMedia({ reducedMotion: 'reduce' });

  await page.goto(url, { waitUntil: 'load', timeout: 30000 });
  // Let Metro finish hydrating / fonts settle before the shot.
  await page.waitForTimeout(1000);
  await page.screenshot({ path: path.join(outDir, 'splash.png') });

  // Reduced motion -> Splash hands off at exactly 3000ms, no exit fade.
  await page.waitForFunction(() => document.title === 'Auth', { timeout: 5000 });
  await page.waitForTimeout(200);
  await page.screenshot({ path: path.join(outDir, 'auth.png') });

  // Guest -> Onboarding (reduced motion -> 100ms hand-off, matching the source).
  await page.getByText('Continue as Guest', { exact: true }).click();
  await page.waitForFunction(() => document.title === 'Onboarding', { timeout: 3000 });
  await page.waitForTimeout(150);
  await page.screenshot({ path: path.join(outDir, 'onboarding-0.png') });

  await page.getByText('Next', { exact: true }).click();
  await page.waitForTimeout(100);
  await page.screenshot({ path: path.join(outDir, 'onboarding-1.png') });

  await page.getByText('Next', { exact: true }).click();
  await page.waitForTimeout(100);
  await page.screenshot({ path: path.join(outDir, 'onboarding-2.png') });

  // Get Started -> Tabs/Home (no delay, matching the source's enterHome()).
  await page.getByText('Get Started', { exact: true }).click();
  await page.waitForFunction(() => document.title === 'Tabs', { timeout: 3000 });
  await page.waitForTimeout(200);
  await page.screenshot({ path: path.join(outDir, 'home.png') });

  // Home -> Inbox tab.
  await page.getByText('Inbox', { exact: true }).click();
  await page.waitForTimeout(200);
  await page.screenshot({ path: path.join(outDir, 'inbox.png') });

  // Transaction History expanded ("View all").
  await page.getByText('View all', { exact: true }).click();
  await page.waitForTimeout(150);
  await page.screenshot({ path: path.join(outDir, 'inbox-expanded.png') });

  // Inbox -> Rewards tab.
  await page.getByRole('button', { name: 'Rewards', exact: true }).click();
  await page.waitForTimeout(200);
  await page.screenshot({ path: path.join(outDir, 'rewards.png') });

  // Rewards -> Profile tab.
  await page.getByRole('button', { name: 'Profile', exact: true }).click();
  await page.waitForTimeout(200);
  await page.screenshot({ path: path.join(outDir, 'profile.png') });

  // Profile -> Home tab -> All Services directory ("View More Services").
  await page.getByRole('button', { name: 'Home', exact: true }).click();
  await page.waitForTimeout(150);
  await page.getByText('View More Services', { exact: true }).click();
  await page.waitForTimeout(200);
  await page.screenshot({ path: path.join(outDir, 'services-directory.png') });

  // Back to Home -> Inventory (Quick Access tile).
  await page.getByLabel('Back to Home').click();
  await page.waitForTimeout(150);
  await page.getByText('Inventory', { exact: true }).click();
  await page.waitForTimeout(200);
  await page.screenshot({ path: path.join(outDir, 'inventory.png') });

  // Category Detail — WiFi (kind:'items'). `.first()` since React Navigation
  // keeps prior screens mounted (see app/testing/README.md's "Investigated,
  // not a bug" note from Phase 5) — text matches can be non-unique.
  await page.getByText('WiFi', { exact: true }).first().click();
  await page.waitForTimeout(200);
  await page.screenshot({ path: path.join(outDir, 'category-detail.png') });

  // Item Detail — Globe 5G Connectivity Voucher (status.type 'unavailable').
  await page.getByText('Globe 5G Connectivity Voucher', { exact: true }).first().click();
  await page.waitForTimeout(200);
  await page.screenshot({ path: path.join(outDir, 'item-detail.png') });

  // Back out to Home (Item Detail -> Category Detail -> Inventory -> Home),
  // then Free Printing via the first Home carousel card.
  await page.getByLabel('Back', { exact: true }).first().click();
  await page.waitForTimeout(150);
  await page.getByLabel('Back to Inventory').first().click();
  await page.waitForTimeout(150);
  await page.getByLabel('Back to Home').first().click();
  await page.waitForTimeout(150);
  await page.getByText('Free Printing', { exact: true }).first().click();
  await page.waitForTimeout(200);
  await page.screenshot({ path: path.join(outDir, 'printing.png') });

  // Free Printing with the settings editor expanded.
  await page.getByLabel('Edit print settings').click();
  await page.waitForTimeout(450);
  await page.screenshot({ path: path.join(outDir, 'printing-editor.png') });

  // Back to Home -> School Supplies via the second Home carousel card.
  await page.getByLabel('Back to Home').first().click();
  await page.waitForTimeout(150);
  await page.getByText('School Supplies', { exact: true }).first().click();
  await page.waitForTimeout(200);
  await page.screenshot({ path: path.join(outDir, 'school-supplies.png') });

  // School Supplies with an item added to the cart (Selected Items card populated).
  await page.getByText('Add Item', { exact: true }).first().click();
  await page.waitForTimeout(150);
  await page.screenshot({ path: path.join(outDir, 'school-supplies-cart.png') });

  // Back to Home -> Hygiene Essentials Granting via the third Home carousel card.
  await page.getByLabel('Back to Home').first().click();
  await page.waitForTimeout(150);
  await page.getByText('Hygiene Kits', { exact: true }).first().click();
  await page.waitForTimeout(200);
  await page.screenshot({ path: path.join(outDir, 'hygiene.png') });

  // Hygiene with an item added to the cart.
  await page.getByText('Add Item', { exact: true }).first().click();
  await page.waitForTimeout(150);
  await page.screenshot({ path: path.join(outDir, 'hygiene-cart.png') });

  // Back to Home (Hygiene's back button always pops to Home when reached via
  // the Home carousel) -> Reviewer Hub via the fourth Home carousel card.
  await page.getByLabel('Back to Inventory').first().click();
  await page.waitForTimeout(150);
  await page.getByText('Reviewer Hub', { exact: true }).first().click();
  await page.waitForTimeout(200);
  await page.screenshot({ path: path.join(outDir, 'reviewer-hub.png') });

  // Reviewer Hub with the digital item added to the cart (exercises the
  // non-default 'Receive'/'✓ Received' verb pair).
  await page.getByText('Receive', { exact: true }).first().click();
  await page.waitForTimeout(150);
  await page.screenshot({ path: path.join(outDir, 'reviewer-hub-cart.png') });

  // Back to Home (Reviewer Hub's back button is the plain, static "Back" —
  // no destination noun) -> Academic Contest Support via the sixth Home
  // carousel card.
  await page.getByLabel('Back', { exact: true }).first().click();
  await page.waitForTimeout(150);
  await page.getByText('Academic Contest Support', { exact: true }).first().click();
  await page.waitForTimeout(200);
  await page.screenshot({ path: path.join(outDir, 'academic-contest.png') });

  // Back to Home -> DRRM-Related Assistance via the seventh Home carousel card.
  await page.getByLabel('Back', { exact: true }).first().click();
  await page.waitForTimeout(150);
  await page.getByText('DRRM-related Assistance', { exact: true }).first().click();
  await page.waitForTimeout(200);
  await page.screenshot({ path: path.join(outDir, 'drrm.png') });

  // Back to Home -> FAQs via the Quick Access tile.
  await page.getByLabel('Back', { exact: true }).first().click();
  await page.waitForTimeout(150);
  await page.getByText('FAQs', { exact: true }).first().click();
  await page.waitForTimeout(200);
  await page.screenshot({ path: path.join(outDir, 'faqs.png') });

  // FAQs with the first question expanded.
  await page.getByText('What is aCICStance Corner?', { exact: true }).first().click();
  await page.waitForTimeout(350);
  await page.screenshot({ path: path.join(outDir, 'faqs-expanded.png') });

  // Back to Home -> All Events via "Check This Out" -> "View More".
  await page.getByLabel('Back to Home', { exact: true }).first().click();
  await page.waitForTimeout(150);
  await page.getByText('View More', { exact: true }).first().click();
  await page.waitForTimeout(200);
  await page.screenshot({ path: path.join(outDir, 'events-list.png') });

  // Event Detail, reached from All Events (fromList: true — closes back to
  // this list, not Home). `.last()` here, not `.first()` — Home's own
  // "Check This Out" carousel card for the same event stays mounted (tab
  // persistence) and resolves first in DOM order this time.
  await page.getByText('Class Suspension', { exact: true }).last().click();
  await page.waitForTimeout(200);
  await page.screenshot({ path: path.join(outDir, 'event-detail.png') });

  await browser.close();
  console.log(`Candidate capture written to ${outDir}`);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
