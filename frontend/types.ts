export type MuscleGroup = 'Chest' | 'Back' | 'Legs' | 'Arms' | 'Shoulders' | 'Core' | 'Cardio' | 'Full Body' | 'Neck';

export interface Exercise {
  id: string;
  name: string;
  muscleGroup: MuscleGroup;
  description: string;
  imageUrl: string;
  category?: string;
  equipment?: string;
  target?: string;
  secondaryMuscles?: string[];
  steps?: string[];
  attribution?: string;
}

export interface WorkoutSet {
  id: string;
  reps: number;
  weight: number;
  completed: boolean;
  missed?: boolean; // ticked with 0 reps: the lifter tried and couldn't do it; not counted
  warmup?: boolean; // a lighter set before the real ones: logged, but never counted
}

// Coaching targets for one exercise in a routine. Every field is optional and left out
// when empty (Firestore rejects undefined values).
export interface ExerciseTarget {
  reps?: string; // free text: "5–7", "10 each leg"
  restSeconds?: number;
  note?: string; // e.g. "start 40–50 kg"
}

// The exercise to do when the machine is taken.
export interface BackupExercise {
  exerciseId: string;
  name: string;
  muscleGroup?: MuscleGroup;
}

export interface LoggedExercise {
  id: string;
  exerciseId: string;
  name?: string;
  muscleGroup?: MuscleGroup;
  sets: WorkoutSet[];
  target?: ExerciseTarget;
  // Only while the workout is running: what to swap to, or the planned exercise after a swap.
  backup?: BackupExercise;
  isBackup?: boolean;
}

export interface WorkoutSession {
  id: string;
  date: string; // ISO string
  name: string;
  exercises: LoggedExercise[];
  durationMinutes: number;
  isEditingPast?: boolean;
  deload?: boolean; // done in a deload week: left out when suggesting the next weight
}

// How fast bodyweight should change, in kg per week. Negative is losing.
export interface WeightPace {
  min: number;
  max: number;
}

export interface UserProfile {
  name: string;
  age: number;
  height: number; // cm
  weight: number; // kg
  goalWeight: number; // kg
  preferredWorkoutTime?: string; // HH:mm
  weightPace?: WeightPace;
}

export interface TemplateExercise extends ExerciseTarget {
  exerciseId: string;
  name: string;
  muscleGroup?: MuscleGroup;
  targetSets: number;
  backup?: BackupExercise;
}

export interface WorkoutTemplate {
  id: string;
  name: string;
  exercises: TemplateExercise[];
  createdAt: string; // ISO string
}

export interface BodyweightEntry {
  id: string;
  date: string; // ISO string
  weight: number; // kg
}

export interface ProgramDay {
  weekday: number; // 0 = Sunday … 6 = Saturday
  templateId: string | null; // null = rest day
  label: string;
}

// One day that differs from the weekly plan: a session moved, skipped or added.
export interface PlanChange {
  date: string; // local day, yyyy-MM-dd
  templateId?: string | null; // missing or null = rest day
}

export interface Program {
  id: string;
  name: string;
  days: ProgramDay[]; // exactly 7, indexed by weekday 0…6
  createdAt: string; // ISO string
  changes?: PlanChange[];
  deloadStart?: string; // first day of a deload week, yyyy-MM-dd
}

export interface AppState {
  profile: UserProfile | null;
  history: WorkoutSession[];
  activeWorkout: WorkoutSession | null;
  templates: WorkoutTemplate[];
  bodyweightLog: BodyweightEntry[];
  program: Program | null;
}
