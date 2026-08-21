#!/usr/bin/env node
// Compares every /candidates/*.png against its /references/*.png counterpart,
// writing a diff PNG + printing a mismatch percentage per pair. Exits non-zero if
// any pair is missing its counterpart, but does NOT fail the process on a high
// mismatch count — visual regression is a judgment call for the phase's own
// validation step to make (see Migration.md's "Fix only discrepancies identified
// during validation"), not a hard CI gate at this stage of the migration.
import { fileURLToPath } from 'node:url';
import path from 'node:path';
import fs from 'node:fs';
import { PNG } from 'pngjs';
import pixelmatch from 'pixelmatch';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const referencesDir = path.resolve(__dirname, '../references');
const candidatesDir = path.resolve(__dirname, '../candidates');
const diffDir = path.resolve(__dirname, '../diffs');

function readPng(file) {
  return PNG.sync.read(fs.readFileSync(file));
}

function main() {
  fs.mkdirSync(diffDir, { recursive: true });

  const candidateFiles = fs.existsSync(candidatesDir)
    ? fs.readdirSync(candidatesDir).filter((f) => f.endsWith('.png'))
    : [];

  if (candidateFiles.length === 0) {
    console.error(`No candidate captures found in ${candidatesDir}. Run capture-candidate.mjs first.`);
    process.exit(1);
  }

  let hadMissingPair = false;

  for (const file of candidateFiles) {
    const refPath = path.join(referencesDir, file);
    const candPath = path.join(candidatesDir, file);
    if (!fs.existsSync(refPath)) {
      console.warn(`⚠ No reference counterpart for "${file}" — skipping.`);
      hadMissingPair = true;
      continue;
    }

    const ref = readPng(refPath);
    const cand = readPng(candPath);

    if (ref.width !== cand.width || ref.height !== cand.height) {
      console.warn(
        `⚠ "${file}" dimension mismatch: reference ${ref.width}x${ref.height} vs candidate ${cand.width}x${cand.height} — skipping pixel diff.`
      );
      continue;
    }

    const diff = new PNG({ width: ref.width, height: ref.height });
    const mismatchedPixels = pixelmatch(ref.data, cand.data, diff.data, ref.width, ref.height, { threshold: 0.1 });
    const totalPixels = ref.width * ref.height;
    const mismatchPct = ((mismatchedPixels / totalPixels) * 100).toFixed(2);

    fs.writeFileSync(path.join(diffDir, file), PNG.sync.write(diff));
    console.log(`${file}: ${mismatchPct}% mismatch (${mismatchedPixels}/${totalPixels} px) -> diffs/${file}`);
  }

  if (hadMissingPair) process.exitCode = 1;
}

main();
