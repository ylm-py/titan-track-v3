import type { Exercise, LoggedExercise, MuscleGroup, WorkoutSession, WorkoutSet, WorkoutTemplate } from '../types';

const muscleGroupsByBodyPart: Record<string, MuscleGroup> = {
  chest: 'Chest', back: 'Back', 'upper legs': 'Legs', 'lower legs': 'Legs',
  'upper arms': 'Arms', 'lower arms': 'Arms', shoulders: 'Shoulders',
  waist: 'Core', cardio: 'Cardio', neck: 'Neck',
};

const legacyExerciseDetails: Record<string, { name: string; muscleGroup: MuscleGroup }> = {
  ex_1: { name: 'Barbell Bench Press', muscleGroup: 'Chest' },
  ex_2: { name: 'Squat', muscleGroup: 'Legs' },
  ex_3: { name: 'Deadlift', muscleGroup: 'Back' },
  ex_4: { name: 'Overhead Press', muscleGroup: 'Shoulders' },
  ex_5: { name: 'Pull-up', muscleGroup: 'Back' },
  ex_6: { name: 'Dumbbell Curl', muscleGroup: 'Arms' },
  ex_7: { name: 'Plank', muscleGroup: 'Core' },
  ex_8: { name: 'Leg Press', muscleGroup: 'Legs' },
};

const isRecord = (value: unknown): value is Record<string, unknown> =>
  typeof value === 'object' && value !== null && !Array.isArray(value);

export const parseCatalogExercise = (id: string, value: unknown): Exercise => {
  if (!isRecord(value)
    || typeof value.name !== 'string' || !value.name.trim()
    || typeof value.body_part !== 'string'
    || typeof value.equipment !== 'string'
    || typeof value.target !== 'string'
    || !isRecord(value.instructions) || typeof value.instructions.en !== 'string') {
    throw new Error(`Exercise ${id} has an invalid dataset format.`);
  }

  let imageUrl = '';
  if (typeof value.image === 'string' && value.image.startsWith('https://')) {
    imageUrl = value.image;
  }
  const steps = isRecord(value.instruction_steps) ? value.instruction_steps.en : undefined;

  return {
    id,
    name: value.name,
    muscleGroup: muscleGroupsByBodyPart[value.body_part] ?? 'Full Body',
    category: value.body_part,
    description: value.instructions.en,
    equipment: value.equipment,
    target: value.target,
    imageUrl,
    steps: Array.isArray(steps) ? steps.filter((step): step is string => typeof step === 'string') : [],
    attribution: typeof value.attribution === 'string' ? value.attribution : '',
  };
};

export const filterExercises = (exercises: Exercise[], search: string, category: string, equipment: string): Exercise[] => {
  const terms = search.trim().toLowerCase().split(/\s+/).filter(Boolean);
  return exercises.filter(exercise => {
    const searchableText = `${exercise.name} ${exercise.category ?? ''} ${exercise.equipment ?? ''} ${exercise.target ?? ''}`.toLowerCase();
    return terms.every(term => searchableText.includes(term))
      && (!category || (exercise.category ?? exercise.muscleGroup) === category)
      && (!equipment || exercise.equipment === equipment);
  });
};

export const getLoggedExerciseDetails = (loggedExercise: LoggedExercise, exercises: Exercise[]) => {
  const catalogExercise = exercises.find(exercise => exercise.id === loggedExercise.exerciseId);
  const legacyExercise = legacyExerciseDetails[loggedExercise.exerciseId];
  return {
    name: loggedExercise.name ?? catalogExercise?.name ?? legacyExercise?.name ?? `Exercise ${loggedExercise.exerciseId}`,
    muscleGroup: loggedExercise.muscleGroup ?? catalogExercise?.muscleGroup ?? legacyExercise?.muscleGroup ?? 'Full Body',
  };
};

const createId = (): string => globalThis.crypto?.randomUUID?.()
  ?? `${Date.now()}_${Math.random().toString(36).slice(2)}`;

export const addCatalogExerciseToSession = (session: WorkoutSession | null, exercise: Exercise): WorkoutSession => {
  if (session?.exercises.some(loggedExercise => loggedExercise.exerciseId === exercise.id)) {
    return session;
  }

  const workout = session ?? {
    id: `ws_${createId()}`,
    date: new Date().toISOString(),
    name: 'Custom Workout',
    exercises: [],
    durationMinutes: 0,
  };

  return {
    ...workout,
    exercises: [...workout.exercises, {
      id: `le_${createId()}`,
      exerciseId: exercise.id,
      name: exercise.name,
      muscleGroup: exercise.muscleGroup,
      sets: [{ id: `set_${createId()}`, reps: 0, weight: 0, completed: false }],
    }],
  };
};

// Epley formula: a quick estimate of a one-rep max from a working set.
export const estimateOneRepMax = (weight: number, reps: number): number =>
  weight > 0 && reps > 0 ? weight * (1 + reps / 30) : 0;

export interface ExerciseStats {
  lastSets: WorkoutSet[];
  lastDate?: string;
  bestWeight: number;
  bestOneRepMax: number;
}

export const getExerciseStats = (
  history: WorkoutSession[],
  exerciseId: string,
  excludeSessionId?: string,
): ExerciseStats => {
  const stats: ExerciseStats = { lastSets: [], bestWeight: 0, bestOneRepMax: 0 };

  const sessions = [...history]
    .filter(session => session.id !== excludeSessionId)
    .sort((first, second) => new Date(second.date).getTime() - new Date(first.date).getTime());

  for (const session of sessions) {
    for (const loggedExercise of session.exercises) {
      if (loggedExercise.exerciseId !== exerciseId) continue;

      const completedSets = loggedExercise.sets.filter(set => set.completed);
      if (!stats.lastDate && completedSets.length > 0) {
        stats.lastSets = completedSets;
        stats.lastDate = session.date;
      }

      for (const set of completedSets) {
        stats.bestWeight = Math.max(stats.bestWeight, set.weight);
        stats.bestOneRepMax = Math.max(stats.bestOneRepMax, estimateOneRepMax(set.weight, set.reps));
      }
    }
  }

  return stats;
};

export const buildSessionFromTemplate = (template: WorkoutTemplate): WorkoutSession => ({
  id: `ws_${createId()}`,
  date: new Date().toISOString(),
  name: template.name,
  durationMinutes: 0,
  exercises: template.exercises.map(templateExercise => ({
    id: `le_${createId()}`,
    exerciseId: templateExercise.exerciseId,
    name: templateExercise.name,
    muscleGroup: templateExercise.muscleGroup,
    sets: Array.from({ length: Math.max(1, templateExercise.targetSets) }, () => ({
      id: `set_${createId()}`,
      reps: 0,
      weight: 0,
      completed: false,
    })),
  })),
});

export const templateFromSession = (
  session: WorkoutSession,
  name: string,
  exercises: Exercise[],
): WorkoutTemplate => ({
  id: `tpl_${createId()}`,
  name,
  createdAt: new Date().toISOString(),
  exercises: session.exercises.map(loggedExercise => {
    const details = getLoggedExerciseDetails(loggedExercise, exercises);
    return {
      exerciseId: loggedExercise.exerciseId,
      name: details.name,
      muscleGroup: details.muscleGroup,
      targetSets: Math.max(1, loggedExercise.sets.length),
    };
  }),
});