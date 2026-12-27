import { doc, getDoc, setDoc } from 'firebase/firestore';
import type { AppState } from '../types';
import { db } from './firebase';

const defaultState: AppState = {
  profile: null,
  history: [],
  activeWorkout: null,
  templates: [],
  bodyweightLog: [],
  program: null,
};

const isRecord = (value: unknown): value is Record<string, unknown> =>
  typeof value === 'object' && value !== null && !Array.isArray(value);

const isUserProfile = (value: unknown): boolean => {
  if (!isRecord(value)) return false;

  return typeof value.name === 'string'
    && typeof value.age === 'number'
    && typeof value.height === 'number'
    && typeof value.weight === 'number'
    && typeof value.goalWeight === 'number'
    && (value.preferredWorkoutTime === undefined || typeof value.preferredWorkoutTime === 'string')
    && (value.weightPace === undefined
      || (isRecord(value.weightPace) && typeof value.weightPace.min === 'number' && typeof value.weightPace.max === 'number'));
};

const isBackup = (value: unknown): boolean =>
  value === undefined || (isRecord(value) && typeof value.exerciseId === 'string' && typeof value.name === 'string');

const isWorkoutSet = (value: unknown): boolean =>
  isRecord(value)
  && typeof value.id === 'string'
  && typeof value.reps === 'number'
  && typeof value.weight === 'number'
  && typeof value.completed === 'boolean'
  && (value.missed === undefined || typeof value.missed === 'boolean')
  && (value.warmup === undefined || typeof value.warmup === 'boolean');

const isLoggedExercise = (value: unknown): boolean =>
  isRecord(value)
  && typeof value.id === 'string'
  && typeof value.exerciseId === 'string'
  && Array.isArray(value.sets)
  && value.sets.every(isWorkoutSet)
  && isBackup(value.backup);

const isWorkoutSession = (value: unknown): boolean =>
  isRecord(value)
  && typeof value.id === 'string'
  && typeof value.date === 'string'
  && typeof value.name === 'string'
  && typeof value.durationMinutes === 'number'
  && Array.isArray(value.exercises)
  && value.exercises.every(isLoggedExercise)
  && (value.isEditingPast === undefined || typeof value.isEditingPast === 'boolean');

const isTemplateExercise = (value: unknown): boolean =>
  isRecord(value)
  && typeof value.exerciseId === 'string'
  && typeof value.name === 'string'
  && typeof value.targetSets === 'number'
  && (value.reps === undefined || typeof value.reps === 'string')
  && (value.restSeconds === undefined || typeof value.restSeconds === 'number')
  && (value.note === undefined || typeof value.note === 'string')
  && isBackup(value.backup);

const isWorkoutTemplate = (value: unknown): boolean =>
  isRecord(value)
  && typeof value.id === 'string'
  && typeof value.name === 'string'
  && typeof value.createdAt === 'string'
  && Array.isArray(value.exercises)
  && value.exercises.every(isTemplateExercise);

const isBodyweightEntry = (value: unknown): boolean =>
  isRecord(value)
  && typeof value.id === 'string'
  && typeof value.date === 'string'
  && typeof value.weight === 'number';

const isProgramDay = (value: unknown): boolean =>
  isRecord(value)
  && typeof value.weekday === 'number'
  && typeof value.label === 'string'
  && (value.templateId === null || typeof value.templateId === 'string');

const isPlanChange = (value: unknown): boolean =>
  isRecord(value)
  && typeof value.date === 'string'
  && (value.templateId === undefined || value.templateId === null || typeof value.templateId === 'string');

const isProgram = (value: unknown): boolean =>
  isRecord(value)
  && typeof value.id === 'string'
  && typeof value.name === 'string'
  && typeof value.createdAt === 'string'
  && Array.isArray(value.days)
  && value.days.every(isProgramDay)
  && (value.changes === undefined || (Array.isArray(value.changes) && value.changes.every(isPlanChange)))
  && (value.deloadStart === undefined || typeof value.deloadStart === 'string');

const isAppState = (value: unknown): value is Omit<AppState, 'templates' | 'bodyweightLog' | 'program'> & { templates?: unknown; bodyweightLog?: unknown; program?: unknown } =>
  isRecord(value)
  && (value.profile === null || isUserProfile(value.profile))
  && Array.isArray(value.history)
  && value.history.every(isWorkoutSession)
  && (value.activeWorkout === null || isWorkoutSession(value.activeWorkout))
  && (value.templates === undefined || (Array.isArray(value.templates) && value.templates.every(isWorkoutTemplate)))
  && (value.bodyweightLog === undefined || (Array.isArray(value.bodyweightLog) && value.bodyweightLog.every(isBodyweightEntry)))
  && (value.program === undefined || value.program === null || isProgram(value.program));

const parseAppState = (value: unknown): AppState => {
  if (!isAppState(value)) {
    throw new Error('Saved workout data has an invalid format');
  }

  return {
    profile: value.profile,
    history: value.history,
    activeWorkout: value.activeWorkout,
    templates: Array.isArray(value.templates) ? (value.templates as AppState['templates']) : [],
    bodyweightLog: Array.isArray(value.bodyweightLog) ? (value.bodyweightLog as AppState['bodyweightLog']) : [],
    program: isProgram(value.program) ? (value.program as AppState['program']) : null,
  };
};

export const loadState = async (userId: string, sync: boolean): Promise<AppState> => {
  const storageKey = `titantrack_data_${userId}`;

  if (sync && db) {
    try {
      const docRef = doc(db, 'users', userId);
      const docSnap = await getDoc(docRef);
      if (docSnap.exists()) {
        const state = parseAppState(docSnap.data());
        localStorage.setItem(storageKey, JSON.stringify(state));
        return state;
      }
    } catch (err) {
      console.error('Could not load Firestore state; falling back to local storage', err);
    }
  }

  try {
    const serializedState = localStorage.getItem(storageKey);
    if (serializedState === null) {
      return defaultState;
    }
    const savedState: unknown = JSON.parse(serializedState);
    return parseAppState(savedState);
  } catch (err) {
    console.error('Could not load state', err);
    return defaultState;
  }
};

export const saveState = async (userId: string, state: AppState, sync: boolean): Promise<void> => {
  saveStateLocal(userId, state);
  if (sync) {
    await syncStateRemote(userId, state);
  }
};

// Writes to localStorage synchronously — fast, runs on every change.
export const saveStateLocal = (userId: string, state: AppState): void => {
  try {
    localStorage.setItem(`titantrack_data_${userId}`, JSON.stringify(state));
  } catch (err) {
    console.error('Could not save state locally', err);
  }
};

// Pushes the full snapshot to Firestore — call this debounced to avoid write amplification.
export const syncStateRemote = async (userId: string, state: AppState): Promise<void> => {
  if (!db) return;
  try {
    const docRef = doc(db, 'users', userId);
    await setDoc(docRef, state);
  } catch (err) {
    console.error('Could not save state to Firestore', err);
  }
};
