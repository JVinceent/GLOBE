#!/usr/bin/env node
// Candidate capture: Expo Web -> Playwright -> /candidates/*.png
//
// Still no `linking` config (nothing to deep-link to for the routes that
// remain PlaceholderScreens), so this walks the one real flow that exists so
// far by waiting on the document title (NavigationContainer sets it to the
// focused route's name): Splash -> (auto hand-off) -> Auth. Extend this as
// later phases add more real, reachable screens.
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

  await browser.close();
  console.log(`Candidate capture written to ${outDir}`);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
