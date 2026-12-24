import assert from 'node:assert/strict';
import test from 'node:test';
import { createDemoState, demoCatalog } from '../frontend/dev/demoAccount.ts';
import { formatKg } from '../frontend/utils/format.ts';

const today = new Date(2026, 11, 24, 12);
const state = createDemoState(today);
const volumes = state.history.map(session => session.exercises
  .flatMap(exercise => exercise.sets)
  .reduce((total, set) => total + set.weight * set.reps, 0));

test('has data for every page, with today still open', () => {
  assert.equal(state.history.length, 15);
  assert.equal(state.templates.length, 3);
  assert.equal(state.bodyweightLog.length, 6);
  assert.equal(state.program.days.length, 7);
  assert.ok(state.program.days[today.getDay()].templateId);
  const days = state.history.map(session => new Date(session.date).toDateString());
  assert.ok(!days.includes(today.toDateString()));
  assert.equal(new Set(days).size, 14); // two workouts share a day
});

test('has volumes that need rounding, and the formatter rounds them', () => {
  assert.ok(volumes.some(volume => String(volume).length > 8));
  for (const volume of volumes) assert.match(formatKg(volume), /^[\d.,\s\u00a0\u202f]+ kg$/);
  assert.ok(volumes.every(volume => formatKg(volume).length <= '12,345.6 kg'.length));
});

test('covers every logged exercise in its own catalog', () => {
  const ids = new Set(demoCatalog.map(exercise => exercise.id));
  assert.ok(state.history.every(session => session.exercises.every(exercise => ids.has(exercise.exerciseId))));
});
