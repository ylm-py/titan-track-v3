import assert from 'node:assert/strict';
import test from 'node:test';
import { formatBodyweight, formatCompact, formatKg, formatNumber } from '../frontend/utils/format.ts';

const grouped = value => value.toLocaleString();

test('drops floating-point leftovers from volume sums', () => {
  const volume = 28.1 * 10 + 41.3 * 11 + 41.3 * 11 + 2.3 * 12;
  assert.notEqual(String(volume), '1217.2'); // the raw sum really is messy
  assert.equal(formatKg(volume), `${grouped(1217.2)} kg`);
  assert.equal(formatKg(4002.00000005), `${grouped(4002)} kg`);
});

test('keeps one decimal at most and no trailing zeros', () => {
  assert.equal(formatNumber(70), '70');
  assert.equal(formatNumber(69.5), grouped(69.5));
  assert.equal(formatNumber(67.70000000000002), grouped(67.7));
  assert.equal(formatNumber(Number.NaN), '0');
});

test('weigh-ins always show two decimals', () => {
  const twoDecimals = value => value.toLocaleString(undefined, { minimumFractionDigits: 2 });
  assert.equal(formatBodyweight(70.2), `${twoDecimals(70.2)} kg`);
  assert.equal(formatBodyweight(72.35), `${twoDecimals(72.35)} kg`);
});

test('shortens axis ticks', () => {
  assert.equal(formatCompact(0), '0');
  assert.equal(formatCompact(500), '500');
  assert.equal(formatCompact(1500.0000000002), `${grouped(1.5)}k`);
  assert.equal(formatCompact(12000), '12k');
});
