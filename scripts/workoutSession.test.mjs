import assert from 'node:assert/strict';
import test from 'node:test';
import {
  findTodaysWorkout, getExerciseStats, isWorkingSet, moveExerciseInSession, replaceExerciseInSession,
} from '../frontend/utils/exercises.ts';

const set = (reps, weight, completed, extra = {}) => ({ id: `s${reps}${weight}${completed}`, reps, weight, completed, ...extra });

const session = {
  id: 'ws_1',
  date: '2026-12-12T10:00:00',
  name: 'Upper A',
  durationMinutes: 60,
  exercises: [
    { id: 'a', exerciseId: '0025', name: 'bench', sets: [set(6, 40, true), set(5, 40, true)], target: { reps: '5–7' } },
    { id: 'b', exerciseId: '0652', name: 'pull-up', sets: [set(6, 0, true), set(6, 0, true), set(0, 0, true)] },
    { id: 'c', exerciseId: '0031', name: 'curl', sets: [set(0, 0, false, { missed: true })] },
  ],
};

test('a set counts only when ticked with reps; bodyweight (0 kg) sets still count', () => {
  assert.equal(isWorkingSet(set(6, 0, true)), true);
  assert.equal(isWorkingSet(set(0, 0, true)), false);
  assert.equal(isWorkingSet(set(0, 0, false, { missed: true })), false);
  const stats = getExerciseStats([session], '0652');
  assert.equal(stats.lastSets.length, 2);
});

test('moves exercises up and down, and ignores moves past either end', () => {
  assert.deepEqual(moveExerciseInSession(session, 'b', -1).exercises.map(e => e.id), ['b', 'a', 'c']);
  assert.deepEqual(moveExerciseInSession(session, 'b', 1).exercises.map(e => e.id), ['a', 'c', 'b']);
  assert.equal(moveExerciseInSession(session, 'a', -1), session);
  assert.equal(moveExerciseInSession(session, 'c', 1), session);
});

test('swaps an exercise in place, keeping set count and target, with empty sets', () => {
  const swapped = replaceExerciseInSession(session, 'a', { id: '0289', name: 'dumbbell bench press', muscleGroup: 'Chest' });
  const first = swapped.exercises[0];
  assert.equal(first.id, 'a');
  assert.equal(first.exerciseId, '0289');
  assert.equal(first.sets.length, 2);
  assert.ok(first.sets.every(s => !s.completed && s.reps === 0));
  assert.deepEqual(first.target, { reps: '5–7' });
  // already in the workout: unchanged
  assert.equal(replaceExerciseInSession(session, 'a', { id: '0652', name: 'pull-up', muscleGroup: 'Back' }), session);
});

test('finds the workout logged today in local time', () => {
  assert.equal(findTodaysWorkout([session], new Date('2026-12-12T22:00:00'))?.id, 'ws_1');
  assert.equal(findTodaysWorkout([session], new Date('2026-12-13T09:00:00')), null);
});
