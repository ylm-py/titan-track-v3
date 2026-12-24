import React, { createContext, useContext, useEffect, useMemo, useRef, useState } from 'react';
import type { Exercise } from '../types';
import { loadExerciseCatalog } from '../services/exercises';
import { DEMO_USER } from '../dev/demoUser';
import { useAppContext } from './AppContext';

// Firestore only shows the catalog to signed-in users, so the demo account brings its own.
const loadCatalogFor = async (userId: string): Promise<Exercise[]> => {
  if (import.meta.env.DEV && userId === DEMO_USER.uid) {
    return (await import('../dev/demoAccount')).demoCatalog;
  }
  return loadExerciseCatalog();
};

interface ExerciseCatalogContextType {
  exercises: Exercise[];
  isLoading: boolean;
  errorMessage: string;
  refreshCatalog: () => void;
}

const ExerciseCatalogContext = createContext<ExerciseCatalogContextType | undefined>(undefined);

export const ExerciseCatalogProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const { user } = useAppContext();
  const userId = user && (user.emailVerified || user.isAnonymous) ? user.uid : '';
  const [attempt, setAttempt] = useState(0);
  const [result, setResult] = useState({ userId: '', exercises: [] as Exercise[], errorMessage: '', isLoading: false });
  const pendingLoad = useRef<{ userId: string; attempt: number; promise: Promise<Exercise[]> } | null>(null);

  useEffect(() => {
    if (!userId) {
      pendingLoad.current = null;
      setResult({ userId: '', exercises: [], errorMessage: '', isLoading: false });
      return;
    }

    let active = true;
    setResult({ userId, exercises: [], errorMessage: '', isLoading: true });
    if (pendingLoad.current?.userId !== userId || pendingLoad.current.attempt !== attempt) {
      pendingLoad.current = { userId, attempt, promise: loadCatalogFor(userId) };
    }
    pendingLoad.current.promise.then(exercises => {
      if (active) setResult({ userId, exercises, errorMessage: '', isLoading: false });
    }).catch(() => {
      if (active) setResult({
        userId, exercises: [], isLoading: false,
        errorMessage: 'Could not load exercises. Check your connection and that the published Firestore rules allow verified users to read exercises.',
      });
    });
    return () => { active = false; };
  }, [userId, attempt]);

  const value = useMemo<ExerciseCatalogContextType>(() => ({
    exercises: result.userId === userId ? result.exercises : [],
    isLoading: Boolean(userId) && (result.userId !== userId || result.isLoading),
    errorMessage: result.userId === userId ? result.errorMessage : '',
    refreshCatalog: () => setAttempt(previous => previous + 1),
  }), [result, userId]);

  return <ExerciseCatalogContext.Provider value={value}>{children}</ExerciseCatalogContext.Provider>;
};

export const useExerciseCatalog = (): ExerciseCatalogContextType => {
  const context = useContext(ExerciseCatalogContext);
  if (!context) throw new Error('useExerciseCatalog must be used within ExerciseCatalogProvider');
  return context;
};