#!/usr/bin/env node
// Candidate capture: Expo Web -> Playwright -> /candidates/*.png
//
// Phase 0 has no `linking` config wired up yet (nothing to deep-link to — every
// route is a PlaceholderScreen), so this only captures whatever the app's initial
// route renders (currently "Splash"). Once a phase migrates a real screen, extend
// this script (or add a `linking` config to NavigationContainer) to target it by
// route instead of relying on the initial screen.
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

  await browser.close();
  console.log(`Candidate capture written to ${outDir}`);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
