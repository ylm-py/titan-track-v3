// Builds ios/TitanTrack/Resources/licenses.json: every licence text in the iPhone app, for its
// "Licences" page. Run it after adding or updating a Swift package:
//
//   npm run build:licenses
//
// Build the iPhone app once first, so the packages are in ios/.build/spm.
import { readFile, readdir, writeFile } from 'node:fs/promises';

const ios = new URL('../ios/', import.meta.url);
const checkouts = new URL('.build/spm/checkouts/', ios);

// In the package list, but not built into the app.
const NOT_IN_APP = new Set(['GoogleAppMeasurement', 'GoogleDataTransport', 'google-ads-on-device-conversion-ios-sdk']);

const entries = [
  { name: 'Exercise data', file: new URL('TitanTrack/Resources/exercise-data-license.txt', ios) },
  { name: 'Body map drawing', file: new URL('TitanTrack/Resources/body-map-license.txt', ios) },
  { name: 'Barlow and Spline Sans Mono fonts', file: new URL('Shared/Fonts/OFL.txt', ios) },
];
for (const name of (await readdir(checkouts)).sort((a, b) => a.localeCompare(b))) {
  if (NOT_IN_APP.has(name) || name.startsWith('.')) continue;
  const license = (await readdir(new URL(`${name}/`, checkouts))).find(file => /^licen[cs]e(\.txt|\.md)?$/i.test(file));
  if (!license) throw new Error(`${name} has no licence file.`);
  entries.push({ name, file: new URL(`${name}/${license}`, checkouts) });
}

// Many packages share the same text, so it is stored once.
const byText = new Map();
for (const { name, file } of entries) {
  const text = (await readFile(file, 'utf8')).replace(/\r\n/g, '\n').trim();
  const key = text.replace(/\s+/g, ' ');
  if (!byText.has(key)) byText.set(key, { names: [], text });
  byText.get(key).names.push(name);
}

const licenses = [...byText.values()];
await writeFile(new URL('TitanTrack/Resources/licenses.json', ios), `${JSON.stringify(licenses, null, 1)}\n`);
console.info(`${entries.length} licences, ${licenses.length} different texts.`);
