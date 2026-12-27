import React, { createContext, useContext, useState, useEffect, ReactNode, useCallback, useMemo } from 'react';
import { onAuthStateChanged } from 'firebase/auth';
import type { User } from 'firebase/auth';
import type { AppState, UserProfile, WorkoutSession, WorkoutSet, WorkoutTemplate, TemplateExercise, BodyweightEntry, Exercise, Program } from '../types';
import { loadState, saveStateLocal, syncStateRemote } from '../services/storage';
import { addCatalogExerciseToSession, addWarmupToSession, applyWeightInSession, buildSessionFromTemplate, moveExerciseInSession, replaceExerciseInSession, swapWithBackupInSession, templateFromSession, toggleWarmupInSession, withoutBackups, workSets } from '../utils/exercises';
import { isDeloadOn, removeTemplateFromProgram } from '../utils/plan';
import { createEmptyProgram } from '../utils/starterPrograms';
import { DEMO_USER } from '../dev/demoUser';
import {
  auth,
  refreshEmailVerification as firebaseRefreshEmailVerification,
  sendVerificationEmail as firebaseSendVerificationEmail,
  sendPasswordReset as firebaseSendPasswordReset,
  signIn as firebaseSignIn,
  signInAsGuest as firebaseSignInAsGuest,
  signInWithGoogle as firebaseSignInWithGoogle,
  signInWithApple as firebaseSignInWithApple,
  signOut as firebaseSignOut,
  signUp as firebaseSignUp,
} from '../services/firebase';

const emptyState: AppState = { profile: null, history: [], activeWorkout: null, templates: [], bodyweightLog: [], program: null };

// Cloud sync only runs for a real, verified account; guests stay local-only.
const canSyncUser = (user: { emailVerified: boolean; isAnonymous: boolean } | null): boolean =>
  Boolean(user && user.emailVerified && !user.isAnonymous);

const canAccessApp = (user: { emailVerified: boolean; isAnonymous: boolean } | null): boolean =>
  Boolean(user && (user.emailVerified || user.isAnonymous));

interface AuthenticatedUser {
  uid: string;
  email: string | null;
  emailVerified: boolean;
  isAnonymous: boolean;
}

const toAuthenticatedUser = (user: User | null): AuthenticatedUser | null => user ? ({
  uid: user.uid,
  email: user.email,
  emailVerified: user.emailVerified,
  isAnonymous: user.isAnonymous,
}) : null;

interface AppContextType extends AppState {
  user: AuthenticatedUser | null;
  isGuest: boolean;
  signIn: (email: string, password: string) => Promise<void>;
  signInWithGoogle: () => Promise<void>;
  signInWithApple: () => Promise<void>;
  signInAsGuest: () => Promise<void>;
  signInAsDemo: () => Promise<void>;
  signUp: (email: string, password: string) => Promise<void>;
  signOut: () => Promise<void>;
  resetPassword: (email: string) => Promise<void>;
  sendVerificationEmail: () => Promise<void>;
  refreshEmailVerification: () => Promise<boolean>;
  updateProfile: (profile: UserProfile) => void;
  logBodyweight: (weight: number) => void;
  deleteBodyweightEntry: (entryId: string) => void;
  startWorkout: (name?: string) => void;
  startWorkoutFromTemplate: (template: WorkoutTemplate) => void;
  saveActiveAsTemplate: (name: string) => void;
  createTemplate: (name: string, exercises: TemplateExercise[]) => void;
  renameTemplate: (templateId: string, name: string) => void;
  updateTemplate: (templateId: string, name: string, exercises: TemplateExercise[]) => void;
  deleteTemplate: (templateId: string) => void;
  applyProgram: (program: Program, templates: WorkoutTemplate[]) => void;
  assignProgramDay: (weekday: number, templateId: string | null) => void;
  clearProgram: () => void;
  resumeWorkout: (session: WorkoutSession) => void;
  editPastWorkout: (session: WorkoutSession) => void;
  addExerciseToWorkout: (exercise: Exercise) => void;
  updateSet: (exerciseId: string, setId: string, updates: Partial<WorkoutSet>) => void;
  addSet: (exerciseId: string) => void;
  addWarmup: (exerciseId: string) => void;
  toggleWarmup: (exerciseId: string, setId: string) => void;
  applyWeight: (exerciseId: string, weight: number, reps?: number) => void;
  removeSet: (exerciseId: string, setId: string) => void;
  removeExercise: (exerciseId: string) => void;
  moveExercise: (exerciseId: string, delta: -1 | 1) => void;
  replaceExercise: (exerciseId: string, exercise: Exercise) => void;
  swapWithBackup: (exerciseId: string) => void;
  finishWorkout: () => void;
  cancelWorkout: () => void;
  deleteWorkoutFromHistory: (sessionId: string) => void;
}

const AppContext = createContext<AppContextType | undefined>(undefined);

export const AppProvider: React.FC<{ children: ReactNode }> = ({ children }) => {
  const [state, setState] = useState<AppState>(emptyState);
  const [user, setUser] = useState<AuthenticatedUser | null>(null);
  const [isInitialized, setIsInitialized] = useState(false);

  useEffect(() => {
    let mounted = true;
    let loadSequence = 0;

    if (!auth) {
      setIsInitialized(true);
      return;
    }

    const unsubscribe = onAuthStateChanged(auth, async authenticatedUser => {
      if (!mounted) return;

      const currentSequence = ++loadSequence;
      setUser(toAuthenticatedUser(authenticatedUser));
      setIsInitialized(false);

      if (!authenticatedUser || !canAccessApp(authenticatedUser)) {
        setState(emptyState);
        setIsInitialized(true);
        return;
      }

      try {
        const loadedState = await loadState(authenticatedUser.uid, canSyncUser(authenticatedUser));
        if (mounted && currentSequence === loadSequence) {
          setState(loadedState);
        }
      } finally {
        if (mounted && currentSequence === loadSequence) {
          setIsInitialized(true);
        }
      }
    });

    return () => {
      mounted = false;
      unsubscribe();
    };
  }, []);

  useEffect(() => {
    if (!(isInitialized && user && canAccessApp(user))) return;

    // Local persistence is instant; the cloud sync is debounced so rapid edits
    // (typing weights, ticking sets) don't fan out into many Firestore writes.
    saveStateLocal(user.uid, state);
    if (!canSyncUser(user)) return;

    const handle = window.setTimeout(() => {
      void syncStateRemote(user.uid, state);
    }, 1500);
    return () => window.clearTimeout(handle);
  }, [state, isInitialized, user]);

  const signIn = useCallback(async (email: string, password: string) => {
    await firebaseSignIn(email, password);
  }, []);

  const signInAsGuest = useCallback(async () => {
    const authenticatedUser = await firebaseSignInAsGuest();
    setUser(toAuthenticatedUser(authenticatedUser));
  }, []);

  // Sample data for local development. Does nothing in a production build.
  const signInAsDemo = useCallback(async () => {
    if (import.meta.env.DEV) {
      const { createDemoState } = await import('../dev/demoAccount');
      setState(createDemoState());
      setUser(DEMO_USER);
    }
  }, []);

  const signInWithGoogle = useCallback(async () => {
    const authenticatedUser = await firebaseSignInWithGoogle();
    setUser(toAuthenticatedUser(authenticatedUser));

    if (user?.isAnonymous && user.uid === authenticatedUser.uid && authenticatedUser.emailVerified) {
      setIsInitialized(false);
      try {
        const loadedState = await loadState(authenticatedUser.uid, canSyncUser(authenticatedUser));
        setState(loadedState);
      } finally {
        setIsInitialized(true);
      }
    }
  }, [user]);

  const signInWithApple = useCallback(async () => {
    const authenticatedUser = await firebaseSignInWithApple();
    setUser(toAuthenticatedUser(authenticatedUser));

    if (user?.isAnonymous && user.uid === authenticatedUser.uid && authenticatedUser.emailVerified) {
      setIsInitialized(false);
      try {
        const loadedState = await loadState(authenticatedUser.uid, canSyncUser(authenticatedUser));
        setState(loadedState);
      } finally {
        setIsInitialized(true);
      }
    }
  }, [user]);

  const signUp = useCallback(async (email: string, password: string) => {
    const authenticatedUser = await firebaseSignUp(email, password);
    setUser(toAuthenticatedUser(authenticatedUser));
  }, []);

  const signOut = useCallback(async () => {
    if (import.meta.env.DEV && user?.uid === DEMO_USER.uid) {
      setUser(null);
      setState(emptyState);
      return;
    }
    await firebaseSignOut();
  }, [user]);

  const resetPassword = useCallback(async (email: string) => {
    await firebaseSendPasswordReset(email);
  }, []);

  const sendVerificationEmail = useCallback(async () => {
    await firebaseSendVerificationEmail();
  }, []);

  const refreshEmailVerification = useCallback(async () => {
    const authenticatedUser = await firebaseRefreshEmailVerification();
    setUser(toAuthenticatedUser(authenticatedUser));

    if (!authenticatedUser?.emailVerified) {
      return false;
    }

    setIsInitialized(false);
    try {
      const loadedState = await loadState(authenticatedUser.uid, canSyncUser(authenticatedUser));
      setState(loadedState);
    } finally {
      setIsInitialized(true);
    }

    return true;
  }, []);

  const updateProfile = useCallback((profile: UserProfile) => {
    setState(prev => ({ ...prev, profile }));
  }, []);

  const logBodyweight = useCallback((weight: number) => {
    if (!Number.isFinite(weight) || weight <= 0) return;
    setState(prev => {
      const entry: BodyweightEntry = { id: `bw_${Date.now()}`, date: new Date().toISOString(), weight };
      const bodyweightLog = [...prev.bodyweightLog, entry].sort(
        (a, b) => new Date(a.date).getTime() - new Date(b.date).getTime(),
      );
      const profile = prev.profile ? { ...prev.profile, weight } : prev.profile;
      return { ...prev, bodyweightLog, profile };
    });
  }, []);

  const deleteBodyweightEntry = useCallback((entryId: string) => {
    setState(prev => ({ ...prev, bodyweightLog: prev.bodyweightLog.filter(entry => entry.id !== entryId) }));
  }, []);

  const startWorkout = useCallback((name: string = 'Custom Workout') => {
    const newWorkout: WorkoutSession = {
      id: `ws_${Date.now()}`,
      date: new Date().toISOString(),
      name,
      exercises: [],
      durationMinutes: 0,
    };
    setState(prev => ({ ...prev, activeWorkout: newWorkout }));
  }, []);

  const startWorkoutFromTemplate = useCallback((template: WorkoutTemplate) => {
    setState(prev => ({ ...prev, activeWorkout: buildSessionFromTemplate(template, isDeloadOn(prev.program, new Date())) }));
  }, []);

  const saveActiveAsTemplate = useCallback((name: string) => {
    setState(prev => {
      if (!prev.activeWorkout || prev.activeWorkout.exercises.length === 0) return prev;
      const template = templateFromSession(prev.activeWorkout, name.trim() || prev.activeWorkout.name, []);
      return { ...prev, templates: [template, ...prev.templates] };
    });
  }, []);

  const deleteTemplate = useCallback((templateId: string) => {
    setState(prev => ({
      ...prev,
      templates: prev.templates.filter(template => template.id !== templateId),
      program: prev.program && removeTemplateFromProgram(prev.program, templateId),
    }));
  }, []);

  const createTemplate = useCallback((name: string, exercises: TemplateExercise[]) => {
    const trimmed = name.trim();
    if (!trimmed || exercises.length === 0) return;
    const template: WorkoutTemplate = {
      id: `tpl_${Date.now()}`,
      name: trimmed,
      exercises,
      createdAt: new Date().toISOString(),
    };
    setState(prev => ({ ...prev, templates: [template, ...prev.templates] }));
  }, []);

  const renameTemplate = useCallback((templateId: string, name: string) => {
    const trimmed = name.trim();
    if (!trimmed) return;
    setState(prev => ({
      ...prev,
      templates: prev.templates.map(template =>
        template.id === templateId ? { ...template, name: trimmed } : template,
      ),
    }));
  }, []);

  // Replaces a routine's name and exercises but keeps its ID, so plan days that use it stay assigned.
  const updateTemplate = useCallback((templateId: string, name: string, exercises: TemplateExercise[]) => {
    const trimmed = name.trim();
    if (!trimmed || exercises.length === 0) return;
    setState(prev => ({
      ...prev,
      templates: prev.templates.map(template =>
        template.id === templateId ? { ...template, name: trimmed, exercises } : template,
      ),
      program: prev.program && {
        ...prev.program,
        days: prev.program.days.map(day => (day.templateId === templateId ? { ...day, label: trimmed } : day)),
      },
    }));
  }, []);

  const applyProgram = useCallback((program: Program, templates: WorkoutTemplate[]) => {
    setState(prev => ({ ...prev, templates: [...templates, ...prev.templates], program }));
  }, []);

  const assignProgramDay = useCallback((weekday: number, templateId: string | null) => {
    setState(prev => {
      const program = prev.program ?? createEmptyProgram();
      const label = templateId
        ? prev.templates.find(template => template.id === templateId)?.name ?? 'Workout'
        : 'Rest';
      return {
        ...prev,
        program: {
          ...program,
          days: program.days.map(day =>
            day.weekday === weekday ? { ...day, templateId, label } : day,
          ),
        },
      };
    });
  }, []);

  const clearProgram = useCallback(() => {
    setState(prev => ({ ...prev, program: null }));
  }, []);

  const resumeWorkout = useCallback((session: WorkoutSession) => {
    setState(prev => ({ ...prev, activeWorkout: session }));
  }, []);

  const editPastWorkout = useCallback((session: WorkoutSession) => {
    setState(prev => ({
      ...prev,
      activeWorkout: { ...session, isEditingPast: true }
    }));
  }, []);

  const addExerciseToWorkout = useCallback((exercise: Exercise) => {
    setState(prev => {
      const activeWorkout = addCatalogExerciseToSession(prev.activeWorkout, exercise);
      return activeWorkout === prev.activeWorkout ? prev : { ...prev, activeWorkout };
    });
  }, []);

  const updateSet = useCallback((exerciseId: string, setId: string, updates: Partial<WorkoutSet>) => {
    setState(prev => {
      if (!prev.activeWorkout) return prev;

      const updatedExercises = prev.activeWorkout.exercises.map(ex => {
        if (ex.id !== exerciseId) return ex;
        return {
          ...ex,
          sets: ex.sets.map(set => set.id === setId ? { ...set, ...updates } : set)
        };
      });

      return {
        ...prev,
        activeWorkout: {
          ...prev.activeWorkout,
          exercises: updatedExercises
        }
      };
    });
  }, []);

  const addSet = useCallback((exerciseId: string) => {
    setState(prev => {
      if (!prev.activeWorkout) return prev;

      const updatedExercises = prev.activeWorkout.exercises.map(ex => {
        if (ex.id !== exerciseId) return ex;

        const lastSet = workSets(ex.sets).at(-1);
        const newSet: WorkoutSet = {
          id: `set_${Date.now()}`,
          reps: lastSet ? lastSet.reps : 0,
          weight: lastSet ? lastSet.weight : 0,
          completed: false
        };

        return {
          ...ex,
          sets: [...ex.sets, newSet]
        };
      });

      return {
        ...prev,
        activeWorkout: {
          ...prev.activeWorkout,
          exercises: updatedExercises
        }
      };
    });
  }, []);

  const addWarmup = useCallback((exerciseId: string) => {
    setState(prev => (prev.activeWorkout
      ? { ...prev, activeWorkout: addWarmupToSession(prev.activeWorkout, exerciseId) }
      : prev));
  }, []);

  const toggleWarmup = useCallback((exerciseId: string, setId: string) => {
    setState(prev => (prev.activeWorkout
      ? { ...prev, activeWorkout: toggleWarmupInSession(prev.activeWorkout, exerciseId, setId) }
      : prev));
  }, []);

  const applyWeight = useCallback((exerciseId: string, weight: number, reps?: number) => {
    setState(prev => (prev.activeWorkout
      ? { ...prev, activeWorkout: applyWeightInSession(prev.activeWorkout, exerciseId, weight, reps) }
      : prev));
  }, []);

  const removeSet = useCallback((exerciseId: string, setId: string) => {
    setState(prev => {
      if (!prev.activeWorkout) return prev;

      const updatedExercises = prev.activeWorkout.exercises.map(ex => {
        if (ex.id !== exerciseId) return ex;
        return {
          ...ex,
          sets: ex.sets.filter(set => set.id !== setId)
        };
      });

      return {
        ...prev,
        activeWorkout: {
          ...prev.activeWorkout,
          exercises: updatedExercises
        }
      };
    });
  }, []);

  const moveExercise = useCallback((exerciseId: string, delta: -1 | 1) => {
    setState(prev => (prev.activeWorkout
      ? { ...prev, activeWorkout: moveExerciseInSession(prev.activeWorkout, exerciseId, delta) }
      : prev));
  }, []);

  const replaceExercise = useCallback((exerciseId: string, exercise: Exercise) => {
    setState(prev => (prev.activeWorkout
      ? { ...prev, activeWorkout: replaceExerciseInSession(prev.activeWorkout, exerciseId, exercise) }
      : prev));
  }, []);

  const swapWithBackup = useCallback((exerciseId: string) => {
    setState(prev => (prev.activeWorkout
      ? { ...prev, activeWorkout: swapWithBackupInSession(prev.activeWorkout, exerciseId) }
      : prev));
  }, []);

  const removeExercise = useCallback((exerciseId: string) => {
    setState(prev => {
      if (!prev.activeWorkout) return prev;
      return {
        ...prev,
        activeWorkout: {
          ...prev.activeWorkout,
          exercises: prev.activeWorkout.exercises.filter(ex => ex.id !== exerciseId)
        }
      };
    });
  }, []);

  const finishWorkout = useCallback(() => {
    setState(prev => {
      if (!prev.activeWorkout) return prev;

      const isEditing = prev.activeWorkout.isEditingPast;
      const completedWorkout: WorkoutSession = withoutBackups(prev.activeWorkout);
      delete completedWorkout.isEditingPast;

      if (!isEditing) {
        const startTime = new Date(prev.activeWorkout.date).getTime();
        const endTime = Date.now();
        const durationMinutes = Math.round((endTime - startTime) / 60000);
        completedWorkout.durationMinutes = durationMinutes > 0 ? durationMinutes : 1;
      }

      let newHistory;
      if (isEditing) {
        // A workout logged afterwards on the iPhone is not in the history yet.
        newHistory = [...prev.history.filter(w => w.id !== completedWorkout.id), completedWorkout]
          .sort((first, second) => new Date(second.date).getTime() - new Date(first.date).getTime());
      } else {
        newHistory = [completedWorkout, ...prev.history];
      }

      return {
        ...prev,
        history: newHistory,
        activeWorkout: null
      };
    });
  }, []);

  const cancelWorkout = useCallback(() => {
    setState(prev => ({ ...prev, activeWorkout: null }));
  }, []);

  const deleteWorkoutFromHistory = useCallback((sessionId: string) => {
    setState(prev => ({
      ...prev,
      history: prev.history.filter(w => w.id !== sessionId)
    }));
  }, []);

  const contextValue = useMemo<AppContextType>(() => ({
    ...state,
    user,
    isGuest: Boolean(user?.isAnonymous),
    signIn,
    signInWithGoogle,
    signInWithApple,
    signInAsGuest,
    signInAsDemo,
    signUp,
    signOut,
    resetPassword,
    sendVerificationEmail,
    refreshEmailVerification,
    updateProfile,
    logBodyweight,
    deleteBodyweightEntry,
    startWorkout,
    startWorkoutFromTemplate,
    saveActiveAsTemplate,
    createTemplate,
    renameTemplate,
    updateTemplate,
    deleteTemplate,
    applyProgram,
    assignProgramDay,
    clearProgram,
    resumeWorkout,
    editPastWorkout,
    addExerciseToWorkout,
    updateSet,
    addSet,
    addWarmup,
    toggleWarmup,
    applyWeight,
    removeSet,
    removeExercise,
    moveExercise,
    replaceExercise,
    swapWithBackup,
    finishWorkout,
    cancelWorkout,
    deleteWorkoutFromHistory,
  }), [
    state,
    user,
    signIn,
    signInWithGoogle,
    signInWithApple,
    signInAsGuest,
    signInAsDemo,
    signUp,
    signOut,
    resetPassword,
    sendVerificationEmail,
    refreshEmailVerification,
    updateProfile,
    logBodyweight,
    deleteBodyweightEntry,
    startWorkout,
    startWorkoutFromTemplate,
    saveActiveAsTemplate,
    createTemplate,
    renameTemplate,
    updateTemplate,
    deleteTemplate,
    applyProgram,
    assignProgramDay,
    clearProgram,
    resumeWorkout,
    editPastWorkout,
    addExerciseToWorkout,
    updateSet,
    addSet,
    addWarmup,
    toggleWarmup,
    applyWeight,
    removeSet,
    removeExercise,
    moveExercise,
    replaceExercise,
    swapWithBackup,
    finishWorkout,
    cancelWorkout,
    deleteWorkoutFromHistory,
  ]);

  if (!isInitialized) {
    return (
      <div className="min-h-screen flex flex-col items-center justify-center text-ink space-y-4">
        <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-brand"></div>
        <p className="text-muted font-medium animate-pulse">Loading your gains...</p>
      </div>
    );
  }

  return (
    <AppContext.Provider value={contextValue}>
      {children}
    </AppContext.Provider>
  );
};

export const useAppContext = () => {
  const context = useContext(AppContext);
  if (context === undefined) {
    throw new Error('useAppContext must be used within an AppProvider');
  }
  return context;
};
