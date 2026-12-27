import assert from 'node:assert/strict';
import test from 'node:test';
import { createDemoState } from '../frontend/dev/demoAccount.ts';
import {
  addWarmupToSession, applyWeightInSession, buildSessionFromTemplate, getExerciseStats, isWorkingSet, replaceExerciseInSession,
  swapWithBackupInSession, templateFromSession, toggleWarmupInSession, withoutBackups,
} from '../frontend/utils/exercises.ts';
import { getExerciseEntries, getExerciseRecords, getLoggedExercises, isBodyweightOnly } from '../frontend/utils/exerciseHistory.ts';
import { parseRepRange, suggestionChanges, suggestWeight, weightStep } from '../frontend/utils/progression.ts';
import { isDeloadOn, removeTemplateFromProgram, templateIdOn, upcomingChanges } from '../frontend/utils/plan.ts';
import { rankReplacements } from '../frontend/utils/swaps.ts';
import { paceStatus, weeklyRate } from '../frontend/utils/weightTrend.ts';
import { explainBarWeight, weightConvention } from '../frontend/utils/weightConvention.ts';

// The iPhone tests cover the same cases, so both apps count and advise the same way.

let nextId = 0;
const set = (reps, weight, completed = true, extra = {}) => ({ id: `s${nextId += 1}`, reps, weight, completed, ...extra });
const session = (day, sets, exerciseId = '0025') => ({
  id: `ws_${nextId += 1}`,
  date: new Date(2026, 11, day, 18).toISOString(),
  name: 'Upper A',
  durationMinutes: 60,
  exercises: [{ id: 'le', exerciseId, name: 'bench', sets }],
});
// Workouts newest first.
const suggest = (workouts, reps = '5–7', equipment = 'barbell') => suggestWeight(
  getExerciseEntries(workouts.map((sets, index) => session(20 - index, sets)), '0025'), { reps }, equipment,
);

test('warm-ups are never counted', () => {
  assert.equal(isWorkingSet(set(10, 20, true, { warmup: true })), false);
  const [entry] = getExerciseEntries([session(1, [set(10, 20, true, { warmup: true }), set(6, 50)])], '0025');
  assert.deepEqual(entry.sets.map(item => item.weight), [50]);
});

test('adds warm-ups before the real sets, at half the weight, and turns them back', () => {
  let current = session(1, [set(6, 55, false)]);
  current = addWarmupToSession(addWarmupToSession(current, 'le'), 'le');
  assert.deepEqual(current.exercises[0].sets.map(item => [Boolean(item.warmup), item.weight]), [[true, 27.5], [true, 27.5], [false, 55]]);
  assert.equal(templateFromSession(current, 'A', []).exercises[0].targetSets, 1);
  assert.equal(replaceExerciseInSession(current, 'le', { id: '0289', name: 'x', muscleGroup: 'Chest' }).exercises[0].sets.length, 1);

  const back = toggleWarmupInSession(current, 'le', current.exercises[0].sets[0].id);
  // Firestore rejects undefined, so the key itself has to go.
  assert.equal('warmup' in back.exercises[0].sets[0], false);
});

test('reads the reps in a target', () => {
  assert.deepEqual(parseRepRange('5–7'), { lower: 5, upper: 7 });
  assert.deepEqual(parseRepRange('8-10'), { lower: 8, upper: 10 });
  assert.deepEqual(parseRepRange('10 each leg'), { lower: 10, upper: 10 });
  for (const text of ['max', '30 s', '30–45 sec', '2 min', '', undefined]) assert.equal(parseRepRange(text), null);
});

test('suggests more weight only when every top set reached the target', () => {
  const reps = { lower: 5, upper: 7 };
  assert.deepEqual(suggest([[set(7, 55), set(7, 55), set(8, 55)]]), { kind: 'increase', weight: 57.5, reps });
  assert.deepEqual(suggest([[set(5, 40), set(5, 50), set(7, 55), set(7, 55)]]), { kind: 'increase', weight: 57.5, reps });
  assert.equal(suggest([[set(7, 55), set(6, 55)]]), null);
  assert.equal(suggest([[set(7, 55), set(7, 55, false)]]), null);
  assert.equal(suggest([[set(7, 55), set(0, 55, false, { missed: true })]]), null);
  assert.equal(suggest([[set(5, 40), set(5, 45), set(7, 55)]]), null);
  assert.equal(suggest([]), null);
  assert.equal(suggest([[set(12, 0), set(12, 0)]], '5–7', 'body weight'), null);
  assert.equal(suggest([[set(7, 20), set(7, 20)]], '5–7', 'assisted'), null);
});

test('suggests less weight after three workouts without one more rep', () => {
  const stuck = () => [set(6, 55), set(5, 55)];
  assert.deepEqual(suggest([stuck(), stuck(), stuck()]), { kind: 'lighten', weight: 47.5 });
  assert.equal(suggest([stuck(), stuck()]), null);
  assert.equal(suggest([[set(6, 55), set(6, 55)], stuck(), stuck()]), null);
  assert.equal(suggest([[set(6, 55), set(5, 55, false)], stuck(), stuck()]), null);
  assert.equal(suggest([[set(6, 47.5), set(6, 47.5)], stuck(), stuck()]), null);
  assert.equal(weightStep('dumbbell', 8), 1);
  assert.equal(weightStep('dumbbell', 18), 2);
  assert.equal(weightStep('cable', 41.3), 2.5);
});

test('using a suggestion leaves done sets and warm-ups alone', () => {
  const current = session(1, [set(10, 20, false, { warmup: true }), set(7, 55), set(0, 0, false)]);
  const suggestion = { kind: 'increase', weight: 57.5, reps: { lower: 5, upper: 7 } };
  const [, , open] = current.exercises[0].sets;
  assert.equal(suggestionChanges(suggestion, open), true);
  const used = applyWeightInSession(current, 'le', suggestion.weight, suggestion.reps.lower).exercises[0].sets;
  assert.deepEqual(used.map(item => [item.weight, item.reps]), [[20, 10], [55, 7], [57.5, 5]]);
  assert.equal(suggestionChanges(suggestion, used[2]), false);
});

test('finds the records and when they happened', () => {
  const history = [
    session(9, [set(3, 60), set(8, 50)]),
    session(5, [set(20, 100, true, { warmup: true }), set(10, 50)]),
    session(1, [set(3, 60)]),
    session(9, [set(5, 200)], 'other'),
  ];
  const entries = getExerciseEntries(history, '0025');
  const records = getExerciseRecords(entries);
  assert.deepEqual(entries.map(entry => entry.id), history.slice(0, 3).map(item => item.id));
  // The same set twice: the first day keeps the record.
  assert.equal(records.heaviest.set.weight, 60);
  assert.equal(records.heaviest.date, history[2].date);
  // 50 × 10 (66.7) beats 60 × 3 (66).
  assert.equal(records.strongest.set.reps, 10);
  assert.equal(records.mostVolume.id, history[0].id);
  assert.equal(isBodyweightOnly(entries), false);
  assert.deepEqual(getExerciseRecords([]), { heaviest: null, strongest: null, mostReps: null, mostVolume: null });
});

test('lists each logged exercise once, newest first', () => {
  const history = [session(1, [set(6, 50)]), session(4, [set(6, 0)], '0652'), session(9, [set(6, 50)]), session(10, [set(0, 0, false)], 'open')];
  assert.deepEqual(getLoggedExercises(history).map(exercise => exercise.exerciseId), ['0025', '0652']);
});

test('the bar is part of the weight', () => {
  assert.deepEqual(weightConvention('barbell', ''), { kind: 'bar', defaultBar: 20 });
  assert.deepEqual(weightConvention('ez barbell', ''), { kind: 'bar', defaultBar: 10 });
  assert.deepEqual(weightConvention('dumbbell', ''), { kind: 'dumbbell' });
  assert.deepEqual(weightConvention('', 'Barbell Bench Press'), { kind: 'bar', defaultBar: 20 });
  assert.deepEqual(weightConvention('cable', ''), { kind: 'plain' });
  assert.equal(explainBarWeight(40, 20), '40 kg = 20 kg bar + 10 kg per side');
  assert.equal(explainBarWeight(20, 20), '20 kg = the empty bar');
  assert.equal(explainBarWeight(15, 20), '15 kg is less than a 20 kg bar');
  assert.equal(explainBarWeight(15, 0), 'Total weight of the bar');
  assert.equal(explainBarWeight(0, 20), 'Log bar and plates together');
});

test('puts known, then common, then similar exercises first when swapping', () => {
  const exercise = (id, target = 'pectorals', secondaryMuscles = []) => ({ id, name: id, target, secondaryMuscles });
  const current = exercise('bench', 'pectorals', ['triceps', 'shoulders']);
  const catalog = [
    current, exercise('a rare one'), exercise('similar', 'pectorals', ['triceps', 'shoulders']),
    exercise('common'), exercise('done before'), exercise('row', 'lats'),
  ];
  const ranked = rankReplacements(catalog, current, new Set(['done before']), new Set(['common']));
  assert.deepEqual(ranked.map(item => item.id), ['done before', 'common', 'similar', 'a rare one']);
});

test('the demo account shows both kinds of advice', () => {
  const { history, templates } = createDemoState(new Date(2026, 11, 24, 12));
  const advice = (exerciseId, equipment) => suggestWeight(
    getExerciseEntries(history, exerciseId), templates.flatMap(item => item.exercises).find(item => item.exerciseId === exerciseId), equipment,
  )?.kind;
  assert.equal(advice('0861', 'cable'), 'increase');
  assert.equal(advice('0201', 'cable'), 'lighten');
});

// December 2026: the 6th is a Sunday.
const program = {
  id: 'p', name: 'Plan', createdAt: '',
  days: Array.from({ length: 7 }, (_, weekday) => ({ weekday, templateId: { 0: 'upper', 2: 'lower' }[weekday] ?? null, label: '' })),
  changes: [{ date: '2026-12-08' }, { date: '2026-12-09', templateId: 'lower' }],
  deloadStart: '2026-12-28',
};

test('a changed day wins over the weekly plan', () => {
  const ids = [6, 8, 9, 15].map(day => templateIdOn(program, new Date(2026, 11, day, 23)));
  assert.deepEqual(ids, ['upper', null, 'lower', 'lower']);
  const changes = upcomingChanges(program, [{ id: 'lower', name: 'Lower A' }], new Date(2026, 11, 9, 12));
  assert.deepEqual(changes.map(change => [change.date.getDate(), change.name]), [[9, 'Lower A']]);
});

test('deleting a routine removes its changes and leaves no undefined value', () => {
  const next = removeTemplateFromProgram({ ...program, changes: [program.changes[1]] }, 'lower');
  assert.equal('changes' in next, false);
  assert.equal(next.days[2].templateId, null);
  assert.equal(next.deloadStart, '2026-12-28');
});

test('a deload lasts seven days, across the new year', () => {
  const days = [new Date(2026, 11, 27, 23), new Date(2026, 11, 28), new Date(2027, 0, 3, 23), new Date(2027, 0, 4)];
  assert.deepEqual(days.map(day => isDeloadOn(program, day)), [false, true, true, false]);
  assert.equal(isDeloadOn(null, days[1]), false);
});

test('a deload workout has half the sets and is left out of advice and "last"', () => {
  const template = { id: 't', name: 'A', createdAt: '', exercises: [{ exerciseId: '0025', name: 'bench', targetSets: 3 }] };
  const built = buildSessionFromTemplate(template, true);
  assert.equal(built.deload, true);
  assert.equal(built.exercises[0].sets.length, 2);
  assert.equal('deload' in buildSessionFromTemplate(template), false);

  const deload = { ...session(20, [set(7, 50), set(7, 50)]), deload: true };
  const normal = session(13, [set(6, 55), set(6, 55)]);
  assert.equal(suggestWeight(getExerciseEntries([deload], '0025'), { reps: '5–7' }, 'barbell'), null);
  assert.equal(getExerciseStats([deload, normal], '0025').lastSets[0].weight, 55);
  assert.equal(getExerciseStats([deload], '0025').lastSets[0].weight, 50);
});

test('a backup swaps in and back, and is gone from the finished workout', () => {
  const backup = { exerciseId: '0100', name: 'chest press', muscleGroup: 'Chest' };
  const template = { id: 't', name: 'A', createdAt: '', exercises: [{ exerciseId: '0025', name: 'bench', muscleGroup: 'Chest', targetSets: 3, backup }] };
  const start = buildSessionFromTemplate(template);
  const { id } = start.exercises[0];
  const swapped = swapWithBackupInSession(start, id);
  assert.equal(swapped.exercises[0].exerciseId, '0100');
  assert.equal(swapped.exercises[0].isBackup, true);
  assert.equal(swapped.exercises[0].sets.length, 3);
  const back = swapWithBackupInSession(swapped, id).exercises[0];
  assert.deepEqual([back.exerciseId, back.backup, 'isBackup' in back], ['0025', backup, false]);
  const finished = withoutBackups(swapped).exercises[0];
  assert.equal('backup' in finished || 'isBackup' in finished, false);
});

test('the weekly rate is a line through four weeks of weigh-ins', () => {
  const now = new Date(2026, 11, 27, 12);
  const log = entries => entries.map(([daysAgo, weight]) => ({ id: `${daysAgo}`, weight, date: new Date(2026, 11, 27 - daysAgo, 12).toISOString() }));
  const gain = { min: 0.25, max: 0.5 };
  assert.equal(weeklyRate(log([[60, 60], [21, 70], [14, 70.4], [7, 70.8], [0, 71.2]]), now), 0.4);
  assert.equal(weeklyRate(log([[10, 70], [0, 71]]), now), null);
  assert.equal(weeklyRate(log([[3, 70], [2, 70], [0, 71]]), now), null);
  assert.deepEqual([0.1, 0.4, 0.7].map(rate => paceStatus(rate, gain)), ['Too slow', 'On track', 'Too fast']);
  assert.deepEqual([-0.1, -0.5, -1.2].map(rate => paceStatus(rate, { min: -0.75, max: -0.25 })), ['Too slow', 'On track', 'Too fast']);
  assert.deepEqual([-0.2, 0, 0.2].map(rate => paceStatus(rate, { min: -0.1, max: 0.1 })), ['Going down', 'On track', 'Going up']);
});
