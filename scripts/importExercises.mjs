import { readFile } from 'node:fs/promises';
import { resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { parseArgs } from 'node:util';

const DATASET_URL = new URL('../exercises-dataset-main/data/exercises.json', import.meta.url);
const BATCH_SIZE = 100;
const MAX_RECORD_BYTES = 90_000;

export const validateExercises = (records) => {
  if (!Array.isArray(records) || records.length === 0) {
    throw new Error('Dataset must be a non-empty JSON array.');
  }

  const seenIds = new Set();
  for (const record of records) {
    if (!record || typeof record !== 'object' || !/^\d{4}$/.test(record.id ?? '')) {
      throw new Error('Every exercise must have a four-digit string ID.');
    }
    if (typeof record.id !== 'string' || seenIds.has(record.id)) {
      throw new Error(`Duplicate or invalid exercise ID: ${record.id}`);
    }
    for (const field of ['name', 'category', 'body_part', 'equipment', 'target', 'image', 'gif_url', 'attribution']) {
      if (typeof record[field] !== 'string' || !record[field].trim()) {
        throw new Error(`Exercise ${record.id} has a missing or invalid ${field}.`);
      }
    }
    if (typeof record.instructions?.en !== 'string'
      || !Array.isArray(record.instruction_steps?.en)
      || !record.instruction_steps.en.every(step => typeof step === 'string')) {
      throw new Error(`Exercise ${record.id} needs English instructions and instruction steps.`);
    }
    if (Buffer.byteLength(JSON.stringify(record), 'utf8') > MAX_RECORD_BYTES) {
      throw new Error(`Exercise ${record.id} exceeds the import size limit (${MAX_RECORD_BYTES} bytes).`);
    }
    seenIds.add(record.id);
  }

  return records;
};

export const upsertExercises = async (database, records, onProgress) => {
  validateExercises(records);
  for (let offset = 0; offset < records.length; offset += BATCH_SIZE) {
    const batch = database.batch();
    const exercises = records.slice(offset, offset + BATCH_SIZE);
    for (const exercise of exercises) {
      batch.set(database.collection('exercises').doc(exercise.id), exercise, { merge: true });
    }
    await batch.commit();
    onProgress?.(offset + exercises.length);
  }
};

const main = async () => {
  const { values } = parseArgs({
    options: {
      project: { type: 'string' },
      'dry-run': { type: 'boolean', default: false },
    },
  });
  if (!values.project?.trim()) {
    throw new Error('Usage: npm run import:exercises -- --project YOUR_PROJECT_ID [--dry-run]');
  }

  const records = validateExercises(JSON.parse(await readFile(DATASET_URL, 'utf8')));
  console.info(`Validated ${records.length} exercises. Target: ${values.project}/(default)/exercises.`);
  if (values['dry-run']) {
    console.info('Dry run complete. No Firebase connection or database writes were made.');
    return;
  }

  const { applicationDefault, deleteApp, initializeApp } = await import('firebase-admin/app');
  const { getFirestore } = await import('firebase-admin/firestore');
  const app = initializeApp({ projectId: values.project, credential: applicationDefault() });
  try {
    await upsertExercises(getFirestore(app), records, count => {
      console.info(`Upserted ${count}/${records.length} exercises.`);
    });
    console.info('Import complete. Existing fields were merged; no documents were deleted.');
  } finally {
    await deleteApp(app);
  }
};

if (process.argv[1] && import.meta.url === pathToFileURL(resolve(process.argv[1])).href) {
  try {
    await main();
  } catch (error) {
    console.error(`Import failed: ${error.message}`);
    console.error('Earlier batches may already be committed. Fix the error and rerun to upsert safely.');
    process.exitCode = 1;
  }
}