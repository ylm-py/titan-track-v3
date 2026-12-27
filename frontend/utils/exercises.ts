import type { Exercise, ExerciseTarget, LoggedExercise, MuscleGroup, WorkoutSession, WorkoutSet, WorkoutTemplate } from '../types';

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
    secondaryMuscles: Array.isArray(value.secondary_muscles)
      ? value.secondary_muscles.filter((muscle): muscle is string => typeof muscle === 'string')
      : [],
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

// A set counts only when it was ticked with at least one rep. A set ticked at 0 reps
// (older data), marked as missed or a warm-up is not training volume and must not show as "last".
export const isWorkingSet = (set: WorkoutSet): boolean => set.completed && set.reps > 0 && !set.warmup;

// The sets that are not warm-ups, done or not. This is the "4" in "4 × 5–7".
export const workSets = (sets: WorkoutSet[]): WorkoutSet[] => sets.filter(set => !set.warmup);

// Not ticked and not missed yet.
export const isOpenSet = (set: WorkoutSet): boolean => !set.completed && !set.missed;

// Local calendar-day key (avoids UTC drift from toISOString).
export const localDateKey = (date: Date): string =>
  `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`;

export const findTodaysWorkout = (history: WorkoutSession[], now: Date = new Date()): WorkoutSession | null => {
  const today = localDateKey(now);
  return history.find(session => localDateKey(new Date(session.date)) === today) ?? null;
};

const freshSets = (count: number): WorkoutSet[] => Array.from({ length: Math.max(1, count) }, () => ({
  id: `set_${createId()}`,
  reps: 0,
  weight: 0,
  completed: false,
}));

// Moves an exercise up (-1) or down (+1) in the workout; no-op at either end.
export const moveExerciseInSession = (session: WorkoutSession, loggedExerciseId: string, delta: -1 | 1): WorkoutSession => {
  const index = session.exercises.findIndex(exercise => exercise.id === loggedExerciseId);
  const target = index + delta;
  if (index < 0 || target < 0 || target >= session.exercises.length) return session;
  const exercises = [...session.exercises];
  [exercises[index], exercises[target]] = [exercises[target], exercises[index]];
  return { ...session, exercises };
};

// Swaps an exercise for another one in this workout only (the routine is untouched).
// Keeps the position, the number of sets and the target; the sets start empty.
export const replaceExerciseInSession = (session: WorkoutSession, loggedExerciseId: string, exercise: Exercise): WorkoutSession => {
  if (session.exercises.some(logged => logged.exerciseId === exercise.id)) return session;
  return {
    ...session,
    exercises: session.exercises.map(logged => (logged.id !== loggedExerciseId ? logged : {
      ...logged,
      exerciseId: exercise.id,
      name: exercise.name,
      muscleGroup: exercise.muscleGroup,
      sets: freshSets(workSets(logged.sets).length),
    })),
  };
};

// Swaps in the planned backup, or swaps back. Keeps the number of sets and the target.
export const swapWithBackupInSession = (session: WorkoutSession, loggedExerciseId: string): WorkoutSession => {
  const current = session.exercises.find(exercise => exercise.id === loggedExerciseId);
  const backup = current?.backup;
  if (!backup || session.exercises.some(exercise => exercise.exerciseId === backup.exerciseId)) return session;
  return updateExercise(session, loggedExerciseId, ({ muscleGroup, isBackup, ...exercise }) => ({
    ...exercise,
    ...backup,
    backup: { exerciseId: exercise.exerciseId, name: exercise.name ?? exercise.exerciseId, ...(muscleGroup ? { muscleGroup } : {}) },
    ...(isBackup ? {} : { isBackup: true }),
    sets: freshSets(workSets(exercise.sets).length),
  }));
};

// A finished workout does not need the backups any more.
export const withoutBackups = (session: WorkoutSession): WorkoutSession => ({
  ...session,
  exercises: session.exercises.map(({ backup: _backup, isBackup: _isBackup, ...exercise }) => exercise),
});

const updateExercise = (
  session: WorkoutSession,
  loggedExerciseId: string,
  update: (exercise: LoggedExercise) => LoggedExercise,
): WorkoutSession => ({
  ...session,
  exercises: session.exercises.map(exercise => (exercise.id === loggedExerciseId ? update(exercise) : exercise)),
});

// Adds a warm-up after the other warm-ups, at about half of the first working weight.
export const addWarmupToSession = (session: WorkoutSession, loggedExerciseId: string): WorkoutSession =>
  updateExercise(session, loggedExerciseId, exercise => {
    const half = (workSets(exercise.sets)[0]?.weight ?? 0) / 2;
    const warmup: WorkoutSet = {
      id: `set_${createId()}`, reps: 10, weight: Math.floor(half / 2.5) * 2.5, completed: false, warmup: true,
    };
    const position = exercise.sets.map(set => Boolean(set.warmup)).lastIndexOf(true) + 1;
    return { ...exercise, sets: [...exercise.sets.slice(0, position), warmup, ...exercise.sets.slice(position)] };
  });

// Turns a set into a warm-up, or back into a set that counts. The field is removed
// instead of set to undefined, which Firestore rejects.
export const toggleWarmupInSession = (session: WorkoutSession, loggedExerciseId: string, setId: string): WorkoutSession =>
  updateExercise(session, loggedExerciseId, exercise => ({
    ...exercise,
    sets: exercise.sets.map(set => {
      if (set.id !== setId) return set;
      if (!set.warmup) return { ...set, warmup: true };
      const { warmup: _warmup, ...counted } = set;
      return counted;
    }),
  }));

// Puts a suggested weight in every working set that is still to do. With `reps`, a heavier
// weight starts again at the bottom of the target.
export const applyWeightInSession = (
  session: WorkoutSession,
  loggedExerciseId: string,
  weight: number,
  reps?: number,
): WorkoutSession => updateExercise(session, loggedExerciseId, exercise => ({
  ...exercise,
  sets: exercise.sets.map(set => (
    isOpenSet(set) && !set.warmup ? { ...set, weight, ...(reps === undefined ? {} : { reps }) } : set
  )),
}));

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

  // A deload week is easy on purpose, so "last" is the workout before it when there is one.
  let lastIsDeload = false;
  for (const session of sessions) {
    for (const loggedExercise of session.exercises) {
      if (loggedExercise.exerciseId !== exerciseId) continue;

      const completedSets = loggedExercise.sets.filter(isWorkingSet);
      if (completedSets.length > 0 && (!stats.lastDate || (lastIsDeload && !session.deload))) {
        stats.lastSets = completedSets;
        stats.lastDate = session.date;
        lastIsDeload = session.deload ?? false;
      }

      for (const set of completedSets) {
        stats.bestWeight = Math.max(stats.bestWeight, set.weight);
        stats.bestOneRepMax = Math.max(stats.bestOneRepMax, estimateOneRepMax(set.weight, set.reps));
      }
    }
  }

  return stats;
};

// Keeps only the target fields that are set, so no undefined value reaches Firestore.
export const cleanTarget = (target: ExerciseTarget): ExerciseTarget => {
  const clean: ExerciseTarget = {};
  const reps = target.reps?.trim();
  const note = target.note?.trim();
  if (reps) clean.reps = reps;
  if (typeof target.restSeconds === 'number' && Number.isFinite(target.restSeconds) && target.restSeconds > 0) {
    clean.restSeconds = Math.round(target.restSeconds);
  }
  if (note) clean.note = note;
  return clean;
};

const hasTarget = (target: ExerciseTarget): boolean => Object.keys(target).length > 0;

export const formatRest = (seconds: number): string => {
  const minutes = Math.floor(seconds / 60);
  const rest = seconds % 60;
  if (minutes === 0) return `${rest}s`;
  return rest === 0 ? `${minutes} min` : `${minutes}:${String(rest).padStart(2, '0')}`;
};

// "4 × 5–7 · rest 3 min · start 40–50 kg"; empty when there is no target to show.
export const formatTarget = (sets: number, target: ExerciseTarget | undefined): string => {
  const clean = cleanTarget(target ?? {});
  if (!hasTarget(clean)) return '';
  return [
    clean.reps ? `${sets} × ${clean.reps}` : `${sets} sets`,
    clean.restSeconds ? `rest ${formatRest(clean.restSeconds)}` : '',
    clean.note ?? '',
  ].filter(Boolean).join(' · ');
};

// In a deload week half of the sets go; the weights stay the same.
export const buildSessionFromTemplate = (template: WorkoutTemplate, isDeload = false): WorkoutSession => ({
  id: `ws_${createId()}`,
  date: new Date().toISOString(),
  name: template.name,
  durationMinutes: 0,
  ...(isDeload ? { deload: true } : {}),
  exercises: template.exercises.map(templateExercise => {
    const target = cleanTarget(templateExercise);
    return {
      id: `le_${createId()}`,
      exerciseId: templateExercise.exerciseId,
      name: templateExercise.name,
      muscleGroup: templateExercise.muscleGroup,
      sets: freshSets(isDeload ? Math.ceil(templateExercise.targetSets / 2) : templateExercise.targetSets),
      ...(hasTarget(target) ? { target } : {}),
      ...(templateExercise.backup ? { backup: templateExercise.backup } : {}),
    };
  }),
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
      targetSets: Math.max(1, workSets(loggedExercise.sets).length),
      ...cleanTarget(loggedExercise.target ?? {}),
      ...(loggedExercise.backup ? { backup: loggedExercise.backup } : {}),
    };
  }),
});