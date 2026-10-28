import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import test from 'node:test';
import { upsertExercises, validateExercises } from './importExercises.mjs';

const records = JSON.parse(await readFile(
  new URL('../exercises-dataset-main/data/exercises.json', import.meta.url), 'utf8',
));

test('validates the bundled dataset and preserves zero-padded string IDs', () => {
  assert.equal(validateExercises(records), records);
  assert.equal(records[0].id, '0001');
});

test('rejects empty data, duplicate IDs, invalid paths, and missing instructions before writing', () => {
  assert.throws(() => validateExercises([]), /non-empty/);
  assert.throws(() => validateExercises([records[0], records[0]]), /Duplicate/);
  assert.throws(() => validateExercises([{ ...records[0], id: '../users' }]), /four-digit/);
  assert.throws(() => validateExercises([{ ...records[0], instructions: null }]), /instructions/);
});

test('upserts by dataset ID, merges extra fields, and splits writes into bounded batches', async () => {
  const documents = new Map([['exercises/0001', { ...records[0], name: 'Old name', customField: true }]]);
  let commitCount = 0;
  const database = {
    collection: name => ({ doc: id => `${name}/${id}` }),
    batch: () => {
      const pending = new Map();
      return {
        set: (path, record, options) => {
          assert.deepEqual(options, { merge: true });
          pending.set(path, record);
        },
        commit: async () => {
          assert.ok(pending.size <= 100);
          for (const [path, record] of pending) {
            documents.set(path, { ...documents.get(path), ...record });
          }
          commitCount += 1;
        },
      };
    },
  };

  await upsertExercises(database, records);
  await upsertExercises(database, records);

  assert.equal(documents.size, records.length);
  assert.equal(documents.get('exercises/0001').name, records[0].name);
  assert.equal(documents.get('exercises/0001').customField, true);
  assert.equal(commitCount, Math.ceil(records.length / 100) * 2);
});

test('stops on a failed batch and rejects invalid records before creating any batch', async () => {
  let batchCount = 0;
  const database = {
    collection: name => ({ doc: id => `${name}/${id}` }),
    batch: () => {
      batchCount += 1;
      return { set: () => {}, commit: async () => { throw new Error('Permission denied'); } };
    },
  };

  await assert.rejects(upsertExercises(database, [records[0], records[0]]), /Duplicate/);
  assert.equal(batchCount, 0);
  await assert.rejects(upsertExercises(database, records), /Permission denied/);
  assert.equal(batchCount, 1);
});