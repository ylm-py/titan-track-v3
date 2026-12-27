import type { WorkoutSession, WorkoutSet } from '../types';
import { estimateOneRepMax, isOpenSet, isWorkingSet, workSets } from './exercises.ts';

// Every past workout with one exercise, and the records in them. The iPhone app has the
// same rules in ExerciseHistory.swift.

export interface ExerciseLogEntry {
  id: string; // the workout's ID
  date: string;
  workoutName: string;
  sets: WorkoutSet[]; // ticked sets with reps, without warm-ups
  missedCount: number;
  openCount: number; // planned but never ticked
  isDeload?: boolean;
}

export interface ExerciseRecord {
  set: WorkoutSet;
  date: string;
}

// Newest first. Workouts where no set counted are left out.
export const getExerciseEntries = (
  history: WorkoutSession[],
  exerciseId: string,
  excludeSessionId?: string,
): ExerciseLogEntry[] => history
  .filter(session => session.id !== excludeSessionId)
  .flatMap(session => {
    const logged = session.exercises.find(exercise => exercise.exerciseId === exerciseId && exercise.sets.some(isWorkingSet));
    if (!logged) return [];
    const planned = workSets(logged.sets);
    return [{
      id: session.id,
      date: session.date,
      workoutName: session.name,
      sets: planned.filter(isWorkingSet),
      missedCount: planned.filter(set => !isWorkingSet(set) && !isOpenSet(set)).length,
      openCount: planned.filter(isOpenSet).length,
      isDeload: session.deload ?? false,
    }];
  })
  .sort((first, second) => new Date(second.date).getTime() - new Date(first.date).getTime());

export const topWeight = (entry: ExerciseLogEntry): number => Math.max(...entry.sets.map(set => set.weight));

export const topSets = (entry: ExerciseLogEntry): WorkoutSet[] => {
  const weight = topWeight(entry);
  return entry.sets.filter(set => set.weight === weight);
};

export const bestOneRepMax = (entry: ExerciseLogEntry): number =>
  Math.max(...entry.sets.map(set => estimateOneRepMax(set.weight, set.reps)));

export const mostReps = (entry: ExerciseLogEntry): number => Math.max(...entry.sets.map(set => set.reps));

export const entryVolume = (entry: ExerciseLogEntry): number =>
  entry.sets.reduce((total, set) => total + set.weight * set.reps, 0);

// No weight was ever logged (pull-ups, crunches), so progress is in reps.
export const isBodyweightOnly = (entries: ExerciseLogEntry[]): boolean => entries.every(entry => topWeight(entry) === 0);

// The best set by `score`, compared left to right. The first day it was done wins a tie.
const bestSet = (entries: ExerciseLogEntry[], score: (set: WorkoutSet) => [number, number]): ExerciseRecord | null => {
  let best: ExerciseRecord | null = null;
  for (const entry of [...entries].reverse()) {
    for (const set of entry.sets) {
      const [first, second] = score(set);
      const [bestFirst, bestSecond] = best ? score(best.set) : [-1, -1];
      if (first > bestFirst || (first === bestFirst && second > bestSecond)) best = { set, date: entry.date };
    }
  }
  return best;
};

export const getExerciseRecords = (entries: ExerciseLogEntry[]) => ({
  heaviest: bestSet(entries, set => [set.weight, set.reps]),
  strongest: bestSet(entries, set => [estimateOneRepMax(set.weight, set.reps), 0]),
  mostReps: bestSet(entries, set => [set.reps, set.weight]),
  mostVolume: entries.reduce<ExerciseLogEntry | null>(
    (best, entry) => (best && entryVolume(best) >= entryVolume(entry) ? best : entry), null,
  ),
});

// Each exercise with at least one set that counted, the most recently trained first.
export const getLoggedExercises = (history: WorkoutSession[]) => {
  const seen = new Set<string>();
  return [...history]
    .sort((first, second) => new Date(second.date).getTime() - new Date(first.date).getTime())
    .flatMap(session => session.exercises)
    .filter(exercise => {
      if (seen.has(exercise.exerciseId) || !exercise.sets.some(isWorkingSet)) return false;
      seen.add(exercise.exerciseId);
      return true;
    });
};
