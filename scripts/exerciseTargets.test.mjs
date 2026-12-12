import assert from 'node:assert/strict';
import test from 'node:test';
import { buildSessionFromTemplate, cleanTarget, formatRest, formatTarget, templateFromSession } from '../frontend/utils/exercises.ts';

const template = {
  id: 'tpl_1',
  name: 'Upper A',
  createdAt: '2026-12-12T00:00:00.000Z',
  exercises: [
    { exerciseId: '0025', name: 'barbell bench press', targetSets: 4, reps: '5–7', restSeconds: 180, note: 'start 40–50 kg' },
    { exerciseId: '0031', name: 'barbell curl', targetSets: 3 },
  ],
};

test('drops empty target fields so nothing undefined is synced', () => {
  assert.deepEqual(cleanTarget({ reps: '  ', restSeconds: undefined, note: '' }), {});
  assert.deepEqual(cleanTarget({ reps: ' 8–12 ', restSeconds: 89.6, note: ' each leg ' }), { reps: '8–12', restSeconds: 90, note: 'each leg' });
  assert.deepEqual(cleanTarget({ restSeconds: 0 }), {});
});

test('formats rest and targets for the logger and routine cards', () => {
  assert.equal(formatRest(45), '45s');
  assert.equal(formatRest(90), '1:30');
  assert.equal(formatRest(180), '3 min');
  assert.equal(formatTarget(4, template.exercises[0]), '4 × 5–7 · rest 3 min · start 40–50 kg');
  assert.equal(formatTarget(3, { restSeconds: 60 }), '3 sets · rest 1 min');
  assert.equal(formatTarget(3, undefined), '');
});

test('carries targets from a routine into the workout and back', () => {
  const session = buildSessionFromTemplate(template);
  assert.deepEqual(session.exercises[0].target, { reps: '5–7', restSeconds: 180, note: 'start 40–50 kg' });
  assert.equal('target' in session.exercises[1], false);
  assert.equal(session.exercises[0].sets.length, 4);

  const saved = templateFromSession(session, 'Copy', []);
  assert.equal(saved.exercises[0].reps, '5–7');
  assert.equal(saved.exercises[0].restSeconds, 180);
  assert.equal('reps' in saved.exercises[1], false);
});
