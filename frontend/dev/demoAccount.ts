import type { AppState, Exercise, MuscleGroup, ProgramDay, WorkoutSession, WorkoutTemplate } from '../types';

// A made-up lifter for testing without a real account. Dates count back from today, so
// the charts always look recent. The same workouts are in
// ios/TitanTrack/Core/Demo/DemoAccount.swift: change both.

interface DemoExercise {
  id: string;
  name: string;
  muscleGroup: MuscleGroup;
  target: string;
  equipment: string;
  startWeight: number;
  weeklyStep: number;
  reps: number;
  drop?: number; // how many reps fewer the last set has (1); 0 makes the app suggest more weight
  hasWarmup?: boolean;
}

// Some weights are odd on purpose (28.1, 41.3): their sums are not exact in binary, which
// is what puts 4002.0000000005 on a chart when a number is not rounded.
// The row reaches its target, so the app suggests more weight. The pushdown is stuck, so it
// suggests less.
const EXERCISES: DemoExercise[] = [
  { id: '0025', name: 'barbell bench press', muscleGroup: 'Chest', target: 'pectorals', equipment: 'barbell', startWeight: 41.3, weeklyStep: 1.2, reps: 8, hasWarmup: true },
  { id: '0861', name: 'cable seated row', muscleGroup: 'Back', target: 'upper back', equipment: 'cable', startWeight: 45, weeklyStep: 2.5, reps: 10, drop: 0 },
  { id: '0603', name: 'lever shoulder press', muscleGroup: 'Shoulders', target: 'delts', equipment: 'leverage machine', startWeight: 28.1, weeklyStep: 1.1, reps: 10 },
  { id: '0201', name: 'cable pushdown', muscleGroup: 'Arms', target: 'triceps', equipment: 'cable', startWeight: 20, weeklyStep: 0, reps: 12 },
  { id: '0031', name: 'barbell curl', muscleGroup: 'Arms', target: 'biceps', equipment: 'barbell', startWeight: 22.3, weeklyStep: 0.7, reps: 10 },
  { id: '0739', name: 'sled 45° leg press', muscleGroup: 'Legs', target: 'glutes', equipment: 'sled machine', startWeight: 110, weeklyStep: 7.5, reps: 10 },
  { id: '0599', name: 'lever seated leg curl', muscleGroup: 'Legs', target: 'hamstrings', equipment: 'leverage machine', startWeight: 41.3, weeklyStep: 1.3, reps: 11 },
  { id: '0585', name: 'lever leg extension', muscleGroup: 'Legs', target: 'quads', equipment: 'leverage machine', startWeight: 37.4, weeklyStep: 1.6, reps: 12 },
  { id: '0605', name: 'lever standing calf raise', muscleGroup: 'Legs', target: 'calves', equipment: 'leverage machine', startWeight: 60, weeklyStep: 2.5, reps: 12 },
  { id: '0175', name: 'cable kneeling crunch', muscleGroup: 'Core', target: 'abs', equipment: 'cable', startWeight: 25, weeklyStep: 1.5, reps: 12 },
  { id: '0652', name: 'pull-up', muscleGroup: 'Back', target: 'lats', equipment: 'body weight', startWeight: 0, weeklyStep: 0, reps: 6 },
  { id: '0150', name: 'cable bar lateral pulldown', muscleGroup: 'Back', target: 'lats', equipment: 'cable', startWeight: 42.6, weeklyStep: 1.4, reps: 10 },
  { id: '0334', name: 'dumbbell lateral raise', muscleGroup: 'Shoulders', target: 'delts', equipment: 'dumbbell', startWeight: 7.1, weeklyStep: 0.3, reps: 14 },
  { id: '0313', name: 'dumbbell hammer curl', muscleGroup: 'Arms', target: 'biceps', equipment: 'dumbbell', startWeight: 10, weeklyStep: 0.5, reps: 10 },
];

const ROUTINES = [
  { id: 'tpl_demo_upper_a', name: 'Demo · Upper A', exerciseIds: ['0025', '0861', '0603', '0201', '0031'] },
  { id: 'tpl_demo_lower', name: 'Demo · Lower', exerciseIds: ['0739', '0599', '0585', '0605', '0175'] },
  { id: 'tpl_demo_upper_b', name: 'Demo · Upper B', exerciseIds: ['0652', '0150', '0334', '0313'] },
];

// Days before today, oldest first. Two workouts share a day; today is still open.
const WORKOUT_DAYS = [32, 30, 28, 25, 23, 21, 18, 16, 14, 11, 9, 7, 4, 2, 2];
const WEIGH_INS: [daysAgo: number, weight: number][] = [[33, 68.35], [26, 68.9], [20, 69.15], [12, 69.7], [6, 69.55], [1, 70.2]];

const exercisesOf = (ids: string[]): DemoExercise[] => EXERCISES.filter(exercise => ids.includes(exercise.id));

const dateAt = (today: Date, daysAgo: number, hour: number): string =>
  new Date(today.getFullYear(), today.getMonth(), today.getDate() - daysAgo, hour).toISOString();

export const demoCatalog: Exercise[] = EXERCISES.map(({ id, name, muscleGroup, target, equipment }) => ({
  id, name, muscleGroup, target, equipment,
  category: muscleGroup.toLowerCase(),
  description: 'Demo exercise: no steps.',
  imageUrl: '',
  steps: ['Demo exercise: no steps.'],
}));

const workout = (today: Date, number: number, daysAgo: number): WorkoutSession => {
  const routine = ROUTINES[number % ROUTINES.length];
  const week = Math.floor(number / ROUTINES.length);
  const isLatest = number === WORKOUT_DAYS.length - 1;
  return {
    id: `ws_demo_${number}`,
    date: dateAt(today, daysAgo, isLatest ? 19 : 17),
    name: routine.name,
    durationMinutes: 52 + number,
    exercises: exercisesOf(routine.exerciseIds).map((exercise, position) => {
      const weight = exercise.startWeight + exercise.weeklyStep * week;
      const workingSets = [exercise.reps, exercise.reps, exercise.reps - (exercise.drop ?? 1)].map((reps, set) => ({
        id: `set_demo_${number}_${position}_${set}`, reps, weight, completed: true,
      }));
      const sets = exercise.hasWarmup
        ? [{ id: `set_demo_${number}_${position}_warmup`, reps: 10, weight: 20, completed: true, warmup: true }, ...workingSets]
        : workingSets;
      return {
        id: `le_demo_${number}_${position}`,
        exerciseId: exercise.id,
        name: exercise.name,
        // The first workout is like an old log: its groups come from the catalog.
        ...(number > 0 && { muscleGroup: exercise.muscleGroup }),
        // One failed set in the latest workout, to check that it never counts.
        sets: isLatest && position === 0
          ? [...sets, { id: 'set_demo_missed', reps: 0, weight, completed: true, missed: true }]
          : sets,
      };
    }),
  };
};

// Two exercises have a backup for when the machine is taken.
const BACKUPS: Record<string, string> = { '0861': '0150', '0031': '0313' };

const backupOf = (id: string) => {
  const backup = EXERCISES.find(exercise => exercise.id === BACKUPS[id]);
  return backup ? { backup: { exerciseId: backup.id, name: backup.name, muscleGroup: backup.muscleGroup } } : {};
};

const templates = (today: Date): WorkoutTemplate[] => ROUTINES.map(({ id, name, exerciseIds }) => ({
  id,
  name,
  createdAt: today.toISOString(),
  exercises: exercisesOf(exerciseIds).map(exercise => ({
    exerciseId: exercise.id,
    name: exercise.name,
    muscleGroup: exercise.muscleGroup,
    targetSets: 3,
    reps: `${exercise.reps - 2}–${exercise.reps}`,
    restSeconds: 90,
    ...backupOf(exercise.id),
  })),
}));

// Today, in 2 days and in 4 days, so the home page always has a routine to start.
const planDays = (today: Date): ProgramDay[] => Array.from({ length: 7 }, (_, weekday) => {
  const offset = (weekday - today.getDay() + 7) % 7;
  const routine = offset % 2 === 0 ? ROUTINES[offset / 2] : undefined;
  return { weekday, templateId: routine?.id ?? null, label: routine?.name ?? 'Rest' };
});

export const createDemoState = (today = new Date()): AppState => ({
  profile: { name: 'Demo Lifter', age: 30, height: 178, weight: 70.2, goalWeight: 75, weightPace: { min: 0.25, max: 0.5 } },
  history: WORKOUT_DAYS.map((daysAgo, number) => workout(today, number, daysAgo)).reverse(),
  activeWorkout: null,
  templates: templates(today),
  bodyweightLog: WEIGH_INS.map(([daysAgo, weight], index) => ({ id: `bw_demo_${index}`, date: dateAt(today, daysAgo, 8), weight })),
  program: { id: 'prog_demo', name: 'Demo plan', createdAt: today.toISOString(), days: planDays(today) },
});
