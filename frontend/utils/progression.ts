import type { ExerciseTarget, WorkoutSet } from '../types';
import { type ExerciseLogEntry, topSets, topWeight } from './exerciseHistory.ts';

// What to lift next time, from what happened last time. The iPhone app has the same rules
// in WeightSuggestion.swift.

export interface RepRange {
  lower: number;
  upper: number;
}

export type WeightSuggestion =
  // Every set at the top weight reached the top of the target reps.
  | { kind: 'increase'; weight: number; reps: RepRange }
  // Three workouts in a row at the same weight without one more rep.
  | { kind: 'lighten'; weight: number };

// The numbers in "5–7", "10" or "10 each leg"; null without a rep count ("max", "30 s").
export const parseRepRange = (text: string | undefined): RepRange | null => {
  const match = /(\d+)(?:\s*[-–—]\s*(\d+))?\s*(s\b|sec|min)?/i.exec(text ?? '');
  if (!match || match[3]) return null;
  const lower = Number(match[1]);
  const upper = match[2] ? Number(match[2]) : lower;
  return lower > 0 && upper >= lower ? { lower, upper } : null;
};

// The smallest usual jump: 1.25 kg on each side of a bar, the next pair of dumbbells, or
// about one plate on a machine.
export const weightStep = (equipment: string, weight: number): number => {
  if (equipment !== 'dumbbell' && equipment !== 'kettlebell') return 2.5;
  return weight < 10 ? 1 : 2;
};

// The entries are newest first.
export const suggestWeight = (
  allEntries: ExerciseLogEntry[],
  target: ExerciseTarget | undefined,
  equipment: string,
): WeightSuggestion | null => {
  // A deload week is easy on purpose, so it says nothing about the next weight.
  const entries = allEntries.filter(entry => !entry.isDeload);
  // On an assisted machine more weight makes it easier, so none of this applies.
  if (equipment === 'assisted' || entries.length === 0) return null;
  const last = entries[0];
  const top = topWeight(last);
  // Pull-ups and crunches without weight: more reps are the way up, not a first plate.
  if (top <= 0) return null;
  const step = weightStep(equipment, top);

  // At least half of the sets at the top weight: one heavy single is not enough.
  const reps = parseRepRange(target?.reps);
  const lastTop = topSets(last);
  if (reps && last.openCount === 0 && last.missedCount === 0
    && lastTop.length * 2 >= last.sets.length
    && lastTop.every(set => set.reps >= reps.upper)) {
    return { kind: 'increase', weight: top + step, reps };
  }

  const recent = entries.slice(0, 3);
  // A workout cut short says nothing about strength.
  if (recent.length < 3 || recent.some(entry => topWeight(entry) !== top || entry.openCount > 0)) return null;
  const [newest, middle, oldest] = recent.map(entry => topSets(entry).reduce((total, set) => total + set.reps, 0));
  if (newest > middle || middle > oldest) return null;
  const lighter = Math.min(Math.floor((top * 0.9) / step) * step, top - step);
  return lighter > 0 ? { kind: 'lighten', weight: lighter } : null;
};

// False once the set already has the suggested weight or goes further.
export const suggestionChanges = (suggestion: WeightSuggestion, set: WorkoutSet): boolean =>
  (suggestion.kind === 'increase' ? set.weight < suggestion.weight : set.weight > suggestion.weight || set.weight === 0);
