import type { Exercise } from '../types';

// The iPhone app has the same order in SwapRanking.swift.

export const trainsSameMuscle = (current: Exercise, other: Exercise): boolean =>
  Boolean(current.target) && other.target === current.target;

// Exercises for the same muscle, the best replacements first: known to you, then common
// ones (with photos), then those with the same helper muscles.
export const rankReplacements = (
  exercises: Exercise[],
  current: Exercise,
  loggedIds: Set<string>,
  illustratedIds: Set<string>,
): Exercise[] => {
  const score = (exercise: Exercise): number => {
    const shared = (exercise.secondaryMuscles ?? []).filter(muscle => current.secondaryMuscles?.includes(muscle)).length;
    return (loggedIds.has(exercise.id) ? 8 : 0) + (illustratedIds.has(exercise.id) ? 4 : 0) + Math.min(shared, 3);
  };
  return exercises
    .filter(exercise => trainsSameMuscle(current, exercise) && exercise.id !== current.id)
    .map(exercise => ({ exercise, score: score(exercise) }))
    .sort((first, second) => second.score - first.score || first.exercise.name.localeCompare(second.exercise.name))
    .map(({ exercise }) => exercise);
};
