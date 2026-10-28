import type { Exercise, Program, WorkoutTemplate } from '../types';

export interface StarterExercise {
  query: string; // matched against the catalog by name
  targetSets: number;
}

export interface StarterDay {
  label: string;
  exercises: StarterExercise[];
}

export interface StarterProgram {
  id: string;
  name: string;
  tagline: string;
  daysPerWeek: number;
  level: string;
  days: StarterDay[];
  // One entry per weekday (0 = Sunday … 6 = Saturday): index into `days`, or null for a rest day.
  schedule: (number | null)[];
}

export const WEEKDAY_LABELS = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
export const WEEKDAY_SHORT = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

export const STARTER_PROGRAMS: StarterProgram[] = [
  {
    id: 'ppl',
    name: 'Push / Pull / Legs',
    tagline: 'A 6-day split that hits every muscle twice a week.',
    daysPerWeek: 6,
    level: 'Intermediate',
    days: [
      {
        label: 'Push',
        exercises: [
          { query: 'barbell bench press', targetSets: 4 },
          { query: 'barbell overhead press', targetSets: 3 },
          { query: 'incline dumbbell press', targetSets: 3 },
          { query: 'dumbbell lateral raise', targetSets: 3 },
          { query: 'triceps pushdown', targetSets: 3 },
        ],
      },
      {
        label: 'Pull',
        exercises: [
          { query: 'barbell deadlift', targetSets: 3 },
          { query: 'pull up', targetSets: 3 },
          { query: 'barbell bent over row', targetSets: 3 },
          { query: 'lat pulldown', targetSets: 3 },
          { query: 'barbell curl', targetSets: 3 },
          { query: 'face pull', targetSets: 3 },
        ],
      },
      {
        label: 'Legs',
        exercises: [
          { query: 'barbell squat', targetSets: 4 },
          { query: 'romanian deadlift', targetSets: 3 },
          { query: 'leg press', targetSets: 3 },
          { query: 'leg curl', targetSets: 3 },
          { query: 'leg extension', targetSets: 3 },
          { query: 'standing calf raise', targetSets: 4 },
        ],
      },
    ],
    schedule: [null, 0, 1, 2, 0, 1, 2],
  },
  {
    id: 'upper-lower',
    name: 'Upper / Lower',
    tagline: 'Four focused sessions — great balance of volume and recovery.',
    daysPerWeek: 4,
    level: 'Beginner · Intermediate',
    days: [
      {
        label: 'Upper',
        exercises: [
          { query: 'barbell bench press', targetSets: 4 },
          { query: 'barbell bent over row', targetSets: 4 },
          { query: 'barbell overhead press', targetSets: 3 },
          { query: 'lat pulldown', targetSets: 3 },
          { query: 'barbell curl', targetSets: 3 },
          { query: 'triceps pushdown', targetSets: 3 },
        ],
      },
      {
        label: 'Lower',
        exercises: [
          { query: 'barbell squat', targetSets: 4 },
          { query: 'romanian deadlift', targetSets: 3 },
          { query: 'leg press', targetSets: 3 },
          { query: 'leg curl', targetSets: 3 },
          { query: 'standing calf raise', targetSets: 4 },
        ],
      },
    ],
    schedule: [null, 0, 1, null, 0, 1, null],
  },
  {
    id: 'full-body',
    name: 'Full Body',
    tagline: 'Three full-body days — ideal when time is tight.',
    daysPerWeek: 3,
    level: 'Beginner',
    days: [
      {
        label: 'Full Body A',
        exercises: [
          { query: 'barbell squat', targetSets: 3 },
          { query: 'barbell bench press', targetSets: 3 },
          { query: 'barbell bent over row', targetSets: 3 },
          { query: 'barbell overhead press', targetSets: 3 },
          { query: 'barbell curl', targetSets: 2 },
        ],
      },
      {
        label: 'Full Body B',
        exercises: [
          { query: 'barbell deadlift', targetSets: 3 },
          { query: 'incline barbell bench press', targetSets: 3 },
          { query: 'lat pulldown', targetSets: 3 },
          { query: 'leg press', targetSets: 3 },
          { query: 'triceps pushdown', targetSets: 2 },
        ],
      },
    ],
    schedule: [null, 0, null, 1, null, 0, null],
  },
  {
    id: 'strong-5x5',
    name: '5×5 Strength',
    tagline: 'Simple barbell strength — five sets of five, three days a week.',
    daysPerWeek: 3,
    level: 'Beginner',
    days: [
      {
        label: 'Workout A',
        exercises: [
          { query: 'barbell squat', targetSets: 5 },
          { query: 'barbell bench press', targetSets: 5 },
          { query: 'barbell bent over row', targetSets: 5 },
        ],
      },
      {
        label: 'Workout B',
        exercises: [
          { query: 'barbell squat', targetSets: 5 },
          { query: 'barbell overhead press', targetSets: 5 },
          { query: 'barbell deadlift', targetSets: 1 },
        ],
      },
    ],
    schedule: [null, 0, null, 1, null, 0, null],
  },
];

const createId = (): string => globalThis.crypto?.randomUUID?.()
  ?? `${Date.now()}_${Math.random().toString(36).slice(2)}`;

const normalize = (value: string): string =>
  value.toLowerCase().replace(/[^a-z0-9 ]/g, ' ').replace(/\s+/g, ' ').trim();

// Resolves a plain-language exercise name to the closest catalog entry.
// Prefers an exact name, then a contiguous phrase match, then the shortest
// name that still contains every search term.
export const matchExercise = (catalog: Exercise[], query: string): Exercise | undefined => {
  const q = normalize(query);
  const terms = q.split(' ').filter(Boolean);
  if (terms.length === 0) return undefined;

  let best: Exercise | undefined;
  let bestScore = -Infinity;

  for (const exercise of catalog) {
    const name = normalize(exercise.name);
    if (!terms.every(term => name.includes(term))) continue;

    let score = 0;
    if (name === q) score += 1000;
    if (name.includes(q)) score += 100;
    score -= Math.abs(name.length - q.length) * 0.5;
    score -= name.length * 0.05;

    if (score > bestScore) {
      bestScore = score;
      best = exercise;
    }
  }

  return best;
};

export interface BuiltProgram {
  program: Program;
  templates: WorkoutTemplate[];
  matched: number;
  requested: number;
}

// Turns a starter preset into real templates (with catalog exercise ids) plus a
// weekly program that points at them. Unmatched exercises are skipped.
export const buildProgramFromStarter = (starter: StarterProgram, catalog: Exercise[]): BuiltProgram => {
  let matched = 0;
  let requested = 0;

  const templates: WorkoutTemplate[] = starter.days.map(day => {
    const exercises = day.exercises
      .map(starterExercise => {
        requested += 1;
        const exercise = matchExercise(catalog, starterExercise.query);
        if (!exercise) return null;
        matched += 1;
        return {
          exerciseId: exercise.id,
          name: exercise.name,
          muscleGroup: exercise.muscleGroup,
          targetSets: starterExercise.targetSets,
        };
      })
      .filter((item): item is NonNullable<typeof item> => item !== null);

    return {
      id: `tpl_${createId()}`,
      name: day.label,
      exercises,
      createdAt: new Date().toISOString(),
    };
  });

  const days = starter.schedule.map((dayIndex, weekday) => ({
    weekday,
    templateId: dayIndex === null ? null : templates[dayIndex].id,
    label: dayIndex === null ? 'Rest' : starter.days[dayIndex].label,
  }));

  const program: Program = {
    id: `prg_${createId()}`,
    name: starter.name,
    days,
    createdAt: new Date().toISOString(),
  };

  return { program, templates, matched, requested };
};

// A blank 7-day rest program the user can fill in manually.
export const createEmptyProgram = (name = 'My Program'): Program => ({
  id: `prg_${createId()}`,
  name,
  days: WEEKDAY_LABELS.map((_, weekday) => ({ weekday, templateId: null, label: 'Rest' })),
  createdAt: new Date().toISOString(),
});
