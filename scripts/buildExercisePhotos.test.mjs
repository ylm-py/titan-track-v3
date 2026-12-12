import assert from 'node:assert/strict';
import test from 'node:test';
import { buildPhotoMap, nameTokens } from './buildExercisePhotos.mjs';

const photo = (id, name, equipment) => ({ id, name, equipment, images: [`${id}/0.jpg`, `${id}/1.jpg`] });

const photos = [
  photo('Barbell_Bench_Press_-_Medium_Grip', 'Barbell Bench Press - Medium Grip', 'barbell'),
  photo('Pullups', 'Pullups', 'body only'),
  photo('Leg_Press', 'Leg Press', 'machine'),
  photo('Reverse_Barbell_Curl', 'Reverse Barbell Curl', 'barbell'),
  photo('Side_Lateral_Raise', 'Side Lateral Raise', 'dumbbell'),
  { id: 'One_Photo', name: 'Barbell Shrug', equipment: 'barbell', images: ['One_Photo/0.jpg'] },
];

test('normalizes spelling differences between the two datasets', () => {
  assert.deepEqual(nameTokens('pull-up'), nameTokens('Pullups'));
  assert.deepEqual(nameTokens('sled 45° leg press (back pov)'), new Set(['machine', 'leg', 'press']));
});

test('matches by name and equipment, and rejects near misses', () => {
  const map = buildPhotoMap([
    { id: '0025', name: 'barbell bench press', equipment: 'barbell' },
    { id: '0652', name: 'pull-up', equipment: 'body weight' },
    { id: '0739', name: 'sled 45в° leg press', equipment: 'sled machine' },
    { id: '0031', name: 'barbell curl', equipment: 'barbell' }, // only "reverse" curl exists
    { id: '0294', name: 'dumbbell bench press', equipment: 'dumbbell' }, // only the barbell one exists
    { id: '0095', name: 'barbell shrug', equipment: 'barbell' }, // photo record has one image
  ], photos, {});
  assert.deepEqual(map, { '0025': 'Barbell_Bench_Press_-_Medium_Grip', '0652': 'Pullups', '0739': 'Leg_Press' });
});

test('applies aliases and fails loudly on an alias without photos', () => {
  const catalog = [{ id: '0334', name: 'dumbbell lateral raise', equipment: 'dumbbell' }];
  assert.deepEqual(buildPhotoMap(catalog, photos, { '0334': 'Side_Lateral_Raise' }), { '0334': 'Side_Lateral_Raise' });
  assert.throws(() => buildPhotoMap(catalog, photos, { '0334': 'Missing' }), /has no photos/);
});
