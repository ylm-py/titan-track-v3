import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import test from 'node:test';
import { addCatalogExerciseToSession, filterExercises, getLoggedExerciseDetails, parseCatalogExercise } from '../frontend/utils/exercises.ts';

const records = JSON.parse(await readFile(new URL('../exercises-dataset-main/data/exercises.json', import.meta.url), 'utf8'));
const exercises = records.map(record => parseCatalogExercise(record.id, record));

test('maps every dataset record with its ID, English instructions, and body-part grouping', () => {
  assert.equal(exercises.length, 1324);
  assert.equal(exercises[0].id, '0001');
  assert.equal(exercises[0].description, records[0].instructions.en);
  assert.deepEqual(exercises[0].steps, records[0].instruction_steps.en);
  assert.equal(exercises[0].muscleGroup, 'Core');
  assert.ok(exercises.some(exercise => exercise.muscleGroup === 'Neck'));
  assert.throws(() => parseCatalogExercise('bad', {}), /invalid dataset format/);
});

test('does not treat local file paths as hosted media and preserves attribution for HTTPS images', () => {
  assert.equal(exercises[0].imageUrl, '');
  const remoteExercise = parseCatalogExercise('0001', { ...records[0], image: 'https://example.com/exercise.jpg' });
  assert.equal(remoteExercise.imageUrl, 'https://example.com/exercise.jpg');
  assert.equal(remoteExercise.attribution, records[0].attribution);
});

test('combines case-insensitive word search, body-part and equipment filters without mutating the catalog', () => {
  const results = filterExercises(exercises, '  BARBELL press ', 'chest', 'barbell');
  assert.ok(results.length > 0);
  assert.ok(results.every(exercise => exercise.name.includes('press') && exercise.category === 'chest' && exercise.equipment === 'barbell'));
  assert.equal(filterExercises(exercises, 'no-such-exercise-12345', '', '').length, 0);
  assert.equal(filterExercises(exercises, '', '', '').length, exercises.length);
  assert.equal(exercises[0].id, '0001');
});

test('resolves live catalog entries, legacy IDs, missing entries, and historical snapshots', () => {
  const logged = { id: 'log-1', exerciseId: exercises[0].id, sets: [] };
  assert.equal(getLoggedExerciseDetails(logged, exercises).name, exercises[0].name);
  assert.equal(getLoggedExerciseDetails({ ...logged, exerciseId: 'ex_1' }, []).name, 'Barbell Bench Press');
  assert.equal(getLoggedExerciseDetails({ ...logged, name: 'Saved name', muscleGroup: 'Back' }, []).name, 'Saved name');
  assert.equal(getLoggedExerciseDetails({ ...logged, exerciseId: 'deleted' }, []).name, 'Exercise deleted');
});

test('starts a workout from a catalog selection and stores its identity and initial set', () => {
  const session = addCatalogExerciseToSession(null, exercises[0]);
  assert.equal(session.exercises.length, 1);
  assert.equal(session.exercises[0].exerciseId, exercises[0].id);
  assert.equal(session.exercises[0].name, exercises[0].name);
  assert.equal(session.exercises[0].muscleGroup, exercises[0].muscleGroup);
  assert.equal(session.exercises[0].sets.length, 1);
  assert.equal(session.exercises[0].sets[0].completed, false);
});

test('adds to an existing workout immutably and ignores duplicate selections', () => {
  const first = addCatalogExerciseToSession(null, exercises[0]);
  const editing = { ...first, isEditingPast: true };
  const second = addCatalogExerciseToSession(editing, exercises[1]);
  assert.equal(first.exercises.length, 1);
  assert.equal(second.exercises.length, 2);
  assert.equal(second.id, first.id);
  assert.equal(second.isEditingPast, true);
  assert.equal(addCatalogExerciseToSession(second, exercises[1]), second);
  assert.notEqual(second.exercises[0].id, second.exercises[1].id);
});