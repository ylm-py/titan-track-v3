import { formatNumber } from './format.ts';

// What the logged number means for an exercise. The iPhone app has the same rules in
// WeightConvention.swift.

export type WeightConvention =
  | { kind: 'bar'; defaultBar: number } // the bar and the plates together
  | { kind: 'dumbbell' } // one dumbbell, not the pair
  | { kind: 'plain' }; // machines, cables and body weight need no explaining

// Bars to choose from, in kilograms. 0 is a fixed bar, with its weight printed on it.
export const BARS = [25, 20, 15, 10, 7.5, 0];

// Without equipment (the catalog has not loaded) the name decides.
export const weightConvention = (equipment: string | undefined, name: string): WeightConvention => {
  const text = equipment || name.toLowerCase();
  if (text.includes('ez bar')) return { kind: 'bar', defaultBar: 10 };
  if (text.includes('trap bar')) return { kind: 'bar', defaultBar: 25 };
  if (text.includes('barbell')) return { kind: 'bar', defaultBar: 20 };
  if (text.includes('dumbbell')) return { kind: 'dumbbell' };
  return { kind: 'plain' };
};

const kg = (value: number): string => `${formatNumber(value, 2)} kg`;

// "40 kg = 20 kg bar + 10 kg per side"
export const explainBarWeight = (total: number, bar: number): string => {
  if (bar === 0) return 'Total weight of the bar';
  if (total <= 0) return 'Log bar and plates together';
  if (total < bar) return `${kg(total)} is less than a ${kg(bar)} bar`;
  if (total === bar) return `${kg(total)} = the empty bar`;
  return `${kg(total)} = ${kg(bar)} bar + ${kg((total - bar) / 2)} per side`;
};
