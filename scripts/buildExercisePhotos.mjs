// Builds frontend/public/exercise-photos.json: catalog exercise ID -> free-exercise-db folder.
//
// The catalog media (Gym visual) can't be reused without a license, so photos come from
// https://github.com/yuhonas/free-exercise-db (Unlicense, public domain). The two datasets
// name exercises differently, so they are matched by normalized name + equipment.
// Only exact matches are kept, plus a hand-checked alias list: a missing photo is better
// than the wrong one.
import { readFile, writeFile } from 'node:fs/promises';
import { resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { parseArgs } from 'node:util';

const OUTPUT_URL = new URL('../frontend/public/exercise-photos.json', import.meta.url);

// Catalog ID -> free-exercise-db ID, for common lifts whose names differ too much to match.
export const PHOTO_ALIASES = {
  '0060': 'EZ-Bar_Skullcrusher', // barbell lying triceps extension skull crusher
  '0091': 'Seated_Barbell_Military_Press', // barbell seated overhead press
  '0150': 'Wide-Grip_Lat_Pulldown', // cable bar lateral pulldown
  '0175': 'Cable_Crunch', // cable kneeling crunch
  '0180': 'Seated_Cable_Rows', // cable low seated row
  '0200': 'Triceps_Pushdown_-_Rope_Attachment', // cable pushdown (with rope attachment)
  '0201': 'Triceps_Pushdown', // cable pushdown
  '0227': 'Cable_Crossover', // cable standing fly
  '0251': 'Dips_-_Chest_Version', // chest dip
  '0274': 'Crunches', // crunch floor
  '0293': 'Bent_Over_Two-Dumbbell_Row', // dumbbell bent over row
  '0308': 'Dumbbell_Flyes', // dumbbell fly
  '0314': 'Incline_Dumbbell_Press', // dumbbell incline bench press
  '0319': 'Incline_Dumbbell_Flyes', // dumbbell incline fly
  '0333': 'Tricep_Dumbbell_Kickback', // dumbbell kickback
  '0334': 'Side_Lateral_Raise', // dumbbell lateral raise
  '0405': 'Seated_Dumbbell_Press', // dumbbell seated shoulder press
  '0410': 'Split_Squat_with_Dumbbells', // dumbbell single leg split squat
  '0447': 'EZ-Bar_Curl', // ez barbell curl
  '0602': 'Reverse_Machine_Flyes', // lever seated reverse fly
  '0770': 'Smith_Machine_Squat', // smith squat
  '0868': 'Standing_Biceps_Cable_Curl', // cable curl
};

const EQUIPMENT = {
  barbell: 'barbell', 'olympic barbell': 'barbell',
  'ez barbell': 'ez', 'e-z curl bar': 'ez',
  machine: 'machine', 'leverage machine': 'machine', 'sled machine': 'machine', 'smith machine': 'smith',
  'body weight': 'body', 'body only': 'body', assisted: 'body', weighted: 'body',
  band: 'band', bands: 'band', 'resistance band': 'band',
  'stability ball': 'ball', 'exercise ball': 'ball',
  cable: 'cable', rope: 'cable',
  dumbbell: 'dumbbell',
  kettlebell: 'kettlebell', kettlebells: 'kettlebell',
  'medicine ball': 'medball',
};

// Words that mean the same thing in both datasets, or carry no meaning for matching ('' = drop).
const SYNONYMS = {
  dumbbells: 'dumbbell', pullup: 'pull', pullups: 'pull', chinup: 'chin', chinups: 'chin',
  situp: 'sit', pushup: 'push', pushups: 'push',
  lever: 'machine', sled: 'machine', leverage: 'machine', olympic: 'barbell',
  tricep: 'triceps', bicep: 'biceps', skullcrusher: 'skull', skullcrushers: 'skull', flye: 'fly',
  freehand: '', natural: '', military: '', ups: '', up: '', crusher: '', crushers: '',
  e: '', z: '', 45: '', degrees: '', degree: '', v: '', 2: '', 3: '',
  with: '', on: '', the: '', a: '', and: '', of: '', to: '', in: '', attachment: '',
  bodyweight: '', body: '', weight: '', only: '', male: '', female: '', pov: '',
  medium: '', version: '', grip: '',
};

export const nameTokens = (name) => {
  const text = name.toLowerCase()
    .replace(/\([^)]*pov\)/g, '')
    .replace(/pull[- ]up/g, 'pullup')
    .replace(/chin-up/g, 'chinup')
    .replace(/push-up/g, 'pushup')
    .replace(/sit-up/g, 'situp')
    .replace(/e-z/g, 'ez');
  const tokens = new Set();
  for (const word of text.match(/[a-z0-9]+/g) ?? []) {
    let token = Object.hasOwn(SYNONYMS, word) ? SYNONYMS[word] : word;
    if (!token) continue;
    if (token.length > 3 && token.endsWith('s') && !token.endsWith('ss')) token = token.slice(0, -1);
    tokens.add(token);
  }
  return tokens;
};

// Name tokens without the equipment word, so "Barbell Curl" and "curl" (barbell) share a key.
const matchKey = (name, equipment) => {
  const equipmentClass = EQUIPMENT[equipment ?? ''] ?? 'other';
  const tokens = [...nameTokens(name)].filter(token => token !== equipmentClass && token !== 'machine');
  return tokens.length ? `${equipmentClass}|${tokens.sort().join(' ')}` : '';
};

const hasTwoPhotos = (record) => Array.isArray(record.images)
  && record.images.length === 2
  && record.images[0] === `${record.id}/0.jpg`
  && record.images[1] === `${record.id}/1.jpg`;

export const buildPhotoMap = (catalog, photoRecords, aliases = PHOTO_ALIASES) => {
  const usable = photoRecords
    .filter(hasTwoPhotos)
    .sort((first, second) => first.id.localeCompare(second.id));
  const usableIds = new Set(usable.map(record => record.id));

  const byKey = new Map();
  for (const record of usable) {
    const key = matchKey(record.name, record.equipment);
    if (key && !byKey.has(key)) byKey.set(key, record.id);
  }

  for (const [catalogId, photoId] of Object.entries(aliases)) {
    if (!usableIds.has(photoId)) throw new Error(`Alias ${catalogId} -> ${photoId} has no photos.`);
  }

  const map = {};
  for (const exercise of [...catalog].sort((first, second) => first.id.localeCompare(second.id))) {
    const photoId = aliases[exercise.id] ?? byKey.get(matchKey(exercise.name, exercise.equipment));
    if (photoId) map[exercise.id] = photoId;
  }
  return map;
};

const main = async () => {
  const { values } = parseArgs({
    options: {
      catalog: { type: 'string', default: 'exercises-dataset-main/data/exercises.json' },
      photos: { type: 'string' },
    },
  });
  if (!values.photos?.trim()) {
    throw new Error('Usage: npm run build:photos -- --photos path/to/free-exercise-db/dist/exercises.json [--catalog path]');
  }

  const catalog = JSON.parse(await readFile(resolve(values.catalog), 'utf8'));
  const photoRecords = JSON.parse(await readFile(resolve(values.photos), 'utf8'));
  const map = buildPhotoMap(catalog, photoRecords);
  await writeFile(OUTPUT_URL, `${JSON.stringify(map)}\n`);
  console.info(`Matched ${Object.keys(map).length}/${catalog.length} exercises to photos.`);
};

if (process.argv[1] && import.meta.url === pathToFileURL(resolve(process.argv[1])).href) {
  try {
    await main();
  } catch (error) {
    console.error(`Photo map failed: ${error.message}`);
    process.exitCode = 1;
  }
}
