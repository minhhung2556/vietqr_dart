// Decodes the images written by tool/scan_check.dart with jsQR and compares the text.
// Usage: node tool/scan_check.js <path to a vietqr-node checkout with dev dependencies installed>
'use strict';
const fs = require('fs');
const path = require('path');
const upstream = path.resolve(process.argv[2] || '.upstream/vietqr-node');
const jsQR = require(path.join(upstream, 'node_modules/jsqr'));
const { PNG } = require(path.join(upstream, 'node_modules/pngjs'));
const jpeg = require(path.join(upstream, 'node_modules/jpeg-js'));

const dir = path.resolve('build/scan');
let failed = 0;
for (const file of fs.readdirSync(dir).filter((f) => /\.(png|jpg)$/.test(f)).sort()) {
  const bytes = fs.readFileSync(path.join(dir, file));
  const image = file.endsWith('.png') ? PNG.sync.read(bytes) : jpeg.decode(bytes, { useTArray: true });
  const code = jsQR(new Uint8ClampedArray(image.data), image.width, image.height);
  const expected = fs.readFileSync(path.join(dir, `${file}.txt`), 'utf8');
  const ok = code && code.data === expected;
  if (!ok) failed++;
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${file} ${image.width}x${image.height}`);
}
process.exit(failed ? 1 : 0);
