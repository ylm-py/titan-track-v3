import assert from 'node:assert/strict';
import test from 'node:test';
import { parsePath, readArtwork, toAbsoluteCubics } from './buildBodyMap.mjs';

test('reads glued numbers and arc flags', () => {
  assert.deepEqual(parsePath('M1 2c.5.5-1-1 3 4'), [['M', 1, 2], ['c', 0.5, 0.5, -1, -1, 3, 4]]);
  assert.deepEqual(parsePath('a1 1 0 011.5 2'), [['a', 1, 1, 0, 0, 1, 1.5, 2]]);
  assert.deepEqual(parsePath('m1 1 2 2'), [['m', 1, 1], ['l', 2, 2]]);
});

test('makes every command absolute', () => {
  assert.equal(toAbsoluteCubics('m10 10l5 0h5v5z'), 'M 10 10 L 15 10 L 20 10 L 20 15 Z');
  assert.equal(toAbsoluteCubics('M10 10c1 1 2 2 3 3'), 'M 10 10 C 11 11 12 12 13 13');
  assert.equal(toAbsoluteCubics('M0 0q3 3 6 0t6 0'), 'M 0 0 C 2 2 4 2 6 0 C 8 -2 10 -2 12 0');
});

test('turns a half circle into two curves through its top', () => {
  const values = toAbsoluteCubics('M0 0a10 10 0 0 1 20 0').split(' ');
  assert.equal(values.filter(value => value === 'C').length, 2);
  assert.deepEqual(values.slice(8, 10).map(Number), [10, -10]);
  assert.deepEqual(values.slice(-2).map(Number), [20, 0]);
});

test('groups the left and right paths of a region', () => {
  const source = 'slug: "chest", path: { left: ["M0 0l1 1z"], right: ["M5 5l1 1z"] } }, { slug: "neck", path: { left: ["M9 9z"] }';
  assert.deepEqual(readArtwork(source), [
    { region: 'chest', path: 'M 0 0 L 1 1 Z M 5 5 L 6 6 Z' },
    { region: 'neck', path: 'M 9 9 Z' },
  ]);
});
