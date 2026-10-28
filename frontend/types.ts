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
  steps?: string[];
  attribution?: string;
}

export interface WorkoutSet {
  id: string;
  reps: number;
  weight: number;
  completed: boolean;
}

export interface LoggedExercise {
  id: string;
  exerciseId: string;
  name?: string;
  muscleGroup?: MuscleGroup;
  sets: WorkoutSet[];
}

export interface WorkoutSession {
  id: string;
  date: string; // ISO string
  name: string;
  exercises: LoggedExercise[];
  durationMinutes: number;
  isEditingPast?: boolean;
}

export interface UserProfile {
  name: string;
  age: number;
  height: number; // cm
  weight: number; // kg
  goalWeight: number; // kg
  preferredWorkoutTime?: string; // HH:mm
}

export interface TemplateExercise {
  exerciseId: string;
  name: string;
  muscleGroup?: MuscleGroup;
  targetSets: number;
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

export interface Program {
  id: string;
  name: string;
  days: ProgramDay[]; // exactly 7, indexed by weekday 0…6
  createdAt: string; // ISO string
}

export interface AppState {
  profile: UserProfile | null;
  history: WorkoutSession[];
  activeWorkout: WorkoutSession | null;
  templates: WorkoutTemplate[];
  bodyweightLog: BodyweightEntry[];
  program: Program | null;
}
