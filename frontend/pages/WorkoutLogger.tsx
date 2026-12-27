import React, { useState, useEffect, useLayoutEffect, useRef } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { Plus, Check, X, Trash2, ChevronLeft, Save, Trophy, ClipboardList, ArrowUp, ArrowDown, Repeat, Flame, TrendingUp } from 'lucide-react';
import { useAppContext } from '../context/AppContext';
import { useExerciseCatalog } from '../context/ExerciseCatalogContext';
import { getLoggedExerciseDetails, getExerciseStats, estimateOneRepMax, formatTarget, isOpenSet, isWorkingSet, workSets } from '../utils/exercises';
import { getExerciseEntries } from '../utils/exerciseHistory';
import { suggestionChanges, suggestWeight } from '../utils/progression';
import { weightConvention } from '../utils/weightConvention';
import { formatNumber } from '../utils/format';
import { showReminderNow } from '../services/notifications';
import ExerciseBrowser from '../components/ExerciseBrowser';
import RestTimer from '../components/RestTimer';
import ExerciseGuide from '../components/ExerciseGuide';
import SuggestionStrip from '../components/SuggestionStrip';
import WeightNote from '../components/WeightNote';
import type { Exercise, WorkoutSet } from '../types';

const REST_SECONDS_KEY = 'titantrack-rest-seconds';
const DEFAULT_REST_SECONDS = 90;

const readDefaultRest = (): number => {
  const stored = Number(localStorage.getItem(REST_SECONDS_KEY));
  return Number.isFinite(stored) && stored >= 15 ? stored : DEFAULT_REST_SECONDS;
};

const playRestChime = () => {
  try {
    const AudioCtx = window.AudioContext || (window as unknown as { webkitAudioContext: typeof AudioContext }).webkitAudioContext;
    const ctx = new AudioCtx();
    const osc = ctx.createOscillator();
    const gain = ctx.createGain();
    osc.connect(gain);
    gain.connect(ctx.destination);
    osc.type = 'sine';
    osc.frequency.value = 880;
    gain.gain.setValueAtTime(0.0001, ctx.currentTime);
    gain.gain.exponentialRampToValueAtTime(0.3, ctx.currentTime + 0.01);
    gain.gain.exponentialRampToValueAtTime(0.0001, ctx.currentTime + 0.45);
    osc.start();
    osc.stop(ctx.currentTime + 0.45);
    osc.onended = () => void ctx.close();
  } catch {
    /* audio unavailable — ignore */
  }
};

const WorkoutLogger: React.FC = () => {
  const { 
    activeWorkout, 
    history,
    addExerciseToWorkout, 
    updateSet, 
    addSet, 
    addWarmup,
    toggleWarmup,
    applyWeight,
    removeSet, 
    removeExercise, 
    moveExercise,
    swapWithBackup,
    replaceExercise,
    finishWorkout, 
    cancelWorkout,
    saveActiveAsTemplate
  } = useAppContext();
  const { exercises } = useExerciseCatalog();
  const navigate = useNavigate();

  const [isAddingExercise, setIsAddingExercise] = useState(false);
  // Logged exercise being swapped for another one (this workout only).
  const [replacingId, setReplacingId] = useState<string | null>(null);
  const [elapsedTime, setElapsedTime] = useState(0);
  const [showCancelConfirm, setShowCancelConfirm] = useState(false);
  const [restTotal, setRestTotal] = useState(readDefaultRest);
  // Length of the rest running now: the exercise's own target, or the default above.
  const [currentRestTotal, setCurrentRestTotal] = useState(restTotal);
  const restIsExerciseTarget = useRef(false);
  const [restEndsAt, setRestEndsAt] = useState<number | null>(null);
  const [restRemaining, setRestRemaining] = useState(0);
  const restNotifiedRef = useRef(false);

  // The exercise list opens at the top, where the best swaps are. Closing it returns to the
  // same place in the workout.
  const isBrowsing = isAddingExercise || replacingId !== null;
  const placeInWorkout = useRef<number | null>(null);
  useLayoutEffect(() => {
    const main = document.querySelector('main');
    if (!main || placeInWorkout.current === null) return;
    main.scrollTop = isBrowsing ? 0 : placeInWorkout.current;
  }, [isBrowsing]);

  const rememberPlace = () => {
    placeInWorkout.current = document.querySelector('main')?.scrollTop ?? null;
  };

  // Rest countdown: tick while a rest is active, fire a chime/vibration/notification at zero.
  useEffect(() => {
    if (restEndsAt === null) return;

    const tick = () => {
      const remaining = Math.max(0, Math.round((restEndsAt - Date.now()) / 1000));
      setRestRemaining(remaining);
      if (remaining <= 0 && !restNotifiedRef.current) {
        restNotifiedRef.current = true;
        setRestEndsAt(null);
        playRestChime();
        if (typeof navigator.vibrate === 'function') navigator.vibrate([180, 80, 180]);
        if (document.hidden) void showReminderNow('Rest complete', 'Time for your next set.');
      }
    };

    tick();
    const interval = setInterval(tick, 250);
    return () => clearInterval(interval);
  }, [restEndsAt]);

  const startRest = (targetSeconds?: number) => {
    const seconds = targetSeconds ?? restTotal;
    restIsExerciseTarget.current = targetSeconds !== undefined;
    restNotifiedRef.current = false;
    setCurrentRestTotal(seconds);
    setRestEndsAt(Date.now() + seconds * 1000);
    setRestRemaining(seconds);
  };

  const adjustRest = (deltaSeconds: number) => {
    setRestEndsAt(prev => (prev ?? Date.now()) + deltaSeconds * 1000);
    setCurrentRestTotal(prev => Math.max(15, prev + deltaSeconds));
    // A routine's per-exercise rest is a one-off; only adjusting the default rest is remembered.
    if (restIsExerciseTarget.current) return;
    setRestTotal(prev => {
      const next = Math.max(15, prev + deltaSeconds);
      try {
        localStorage.setItem(REST_SECONDS_KEY, String(next));
      } catch {
        /* storage blocked — ignore */
      }
      return next;
    });
  };

  const skipRest = () => {
    restNotifiedRef.current = true;
    setRestEndsAt(null);
  };

  // Timer logic
  useEffect(() => {
    if (!activeWorkout || activeWorkout.isEditingPast) return;
    
    const startTime = new Date(activeWorkout.date).getTime();
    
    const updateTimer = () => {
      const now = new Date().getTime();
      setElapsedTime(Math.floor((now - startTime) / 1000));
    };
    
    updateTimer(); // Initial call
    const interval = setInterval(updateTimer, 1000);
    
    return () => clearInterval(interval);
  }, [activeWorkout]);

  const formatTime = (seconds: number) => {
    const h = Math.floor(seconds / 3600);
    const m = Math.floor((seconds % 3600) / 60);
    const s = seconds % 60;
    if (h > 0) return `${h}:${m.toString().padStart(2, '0')}:${s.toString().padStart(2, '0')}`;
    return `${m.toString().padStart(2, '0')}:${s.toString().padStart(2, '0')}`;
  };

  if (!activeWorkout) {
    return (
      <div className="min-h-[60vh] flex flex-col items-center justify-center text-center space-y-4">
        <p className="text-muted">No active workout.</p>
        <button 
          onClick={() => navigate('/')}
          className="bg-brand text-on-brand px-6 py-2 rounded-lg font-medium cursor-pointer hover:bg-brand-strong transition-colors"
        >
          Go to Dashboard
        </button>
      </div>
    );
  }

  const handleFinish = () => {
    finishWorkout();
    navigate('/');
  };

  const confirmCancel = () => {
    cancelWorkout();
    setShowCancelConfirm(false);
    navigate('/');
  };

  const handleSelectExercise = (exercise: Exercise) => {
    addExerciseToWorkout(exercise);
    setIsAddingExercise(false);
  };

  const handleSaveAsRoutine = () => {
    if (!activeWorkout || activeWorkout.exercises.length === 0) return;
    const name = window.prompt('Name this routine', activeWorkout.name);
    if (name === null) return;
    saveActiveAsTemplate(name);
  };

  // Tick with reps entered: done. Tick with 0 reps: missed (tried, couldn't do it; not counted).
  // Tick a done or missed set again: back to not done.
  const handleToggleSet = (exerciseId: string, set: WorkoutSet, restSeconds?: number) => {
    if (set.completed || set.missed) {
      updateSet(exerciseId, set.id, { completed: false, missed: false });
      return;
    }
    if (set.reps <= 0) {
      updateSet(exerciseId, set.id, { completed: false, missed: true });
      return;
    }
    updateSet(exerciseId, set.id, { completed: true, missed: false });
    if (!activeWorkout?.isEditingPast) {
      startRest(restSeconds);
    }
  };

  const handleReplaceExercise = (exercise: Exercise) => {
    if (replacingId) replaceExercise(replacingId, exercise);
    setReplacingId(null);
  };

  // --- Swap Exercise View ---
  if (replacingId) {
    const current = activeWorkout.exercises.find(exercise => exercise.id === replacingId);
    return (
      <div className="space-y-4">
        <header className="flex items-center gap-4 mb-6">
          <button aria-label="Back to workout" title="Back to workout" onClick={() => setReplacingId(null)} className="p-2 bg-surface rounded-full text-muted hover:text-brand cursor-pointer transition-colors">
            <ChevronLeft size={24} />
          </button>
          <div className="min-w-0">
            <h1 className="font-display text-xl font-bold text-ink uppercase tracking-wide">Swap Exercise</h1>
            {current && <p className="text-sm text-muted truncate">Replacing {current.name ?? 'exercise'} for this workout only</p>}
          </div>
        </header>

        <ExerciseBrowser onSelect={handleReplaceExercise} selectedIds={activeWorkout.exercises.map(exercise => exercise.exerciseId)} replacingId={current?.exerciseId} />
      </div>
    );
  }

  // --- Add Exercise Modal/View ---
  if (isAddingExercise) {
    return (
      <div className="space-y-4">
        <header className="flex items-center gap-4 mb-6">
          <button aria-label="Back to workout" title="Back to workout" onClick={() => setIsAddingExercise(false)} className="p-2 bg-surface rounded-full text-muted hover:text-brand cursor-pointer transition-colors">
            <ChevronLeft size={24} />
          </button>
          <h1 className="font-display text-xl font-bold text-ink uppercase tracking-wide">Add Exercise</h1>
        </header>

        <ExerciseBrowser onSelect={handleSelectExercise} selectedIds={activeWorkout.exercises.map(exercise => exercise.exerciseId)} />
      </div>
    );
  }

  // --- Main Logger View ---
  return (
    <div className="flex flex-col pb-28 md:pb-24 relative">
      {/* Custom Confirm Modal */}
      {showCancelConfirm && (
        <div className="fixed inset-0 bg-black/60 backdrop-blur-sm z-50 flex items-center justify-center p-4">
          <div className="bg-surface border border-line p-6 rounded-2xl max-w-sm w-full shadow-plate">
            <h3 className="font-display text-xl font-bold text-ink mb-2 uppercase tracking-wide">Cancel Workout?</h3>
            <p className="text-muted mb-6">
              {activeWorkout.isEditingPast 
                ? 'Discard changes to this workout? The original will remain in your history.' 
                : 'Are you sure you want to cancel? No data will be saved.'}
            </p>
            <div className="flex gap-3">
              <button 
                onClick={() => setShowCancelConfirm(false)} 
                className="flex-1 py-2.5 rounded-xl font-medium bg-canvas border border-line text-ink hover:bg-surface-2 transition-colors cursor-pointer"
              >
                No, Resume
              </button>
              <button 
                onClick={confirmCancel} 
                className="flex-1 py-2.5 rounded-xl font-medium bg-danger hover:brightness-110 text-white transition-all cursor-pointer"
              >
                Yes, Cancel
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Header */}
      <header className="flex justify-between items-center mb-6 sticky top-0 bg-canvas/90 backdrop-blur-md py-4 z-10">
        <div>
          <h1 className="font-display text-xl font-bold text-ink uppercase tracking-wide">{activeWorkout.name}</h1>
          <p className="text-brand font-mono text-sm">
            {activeWorkout.isEditingPast 
              ? `${activeWorkout.durationMinutes} min (Editing)` 
              : formatTime(elapsedTime)}
          </p>
        </div>
        <button 
          onClick={handleFinish}
          className="bg-ok hover:brightness-110 text-white px-4 py-2 rounded-lg font-medium text-sm flex items-center gap-2 transition-all shadow-plate cursor-pointer"
        >
          <Save size={16} />
          {activeWorkout.isEditingPast ? 'Save Changes' : 'Finish'}
        </button>
      </header>

      {!activeWorkout.isEditingPast && activeWorkout.exercises.length > 0 && (
        <p className="text-xs text-faint mb-4">Couldn't do a set? Leave reps at 0 and tick it: it's marked missed and not counted. Tap a set's number to make it a warm-up.</p>
      )}

      {activeWorkout.deload && (
        <p className="text-sm text-brand mb-4">Deload week: same weights, half the sets. Leave every set feeling easy.</p>
      )}

      {/* Exercises List */}
      <div className="space-y-6">
        {activeWorkout.exercises.length === 0 ? (
          <div className="text-center py-12 text-faint">
            <p>No exercises added yet.</p>
            <p className="text-sm mt-1">Tap the button below to start.</p>
          </div>
        ) : (
          activeWorkout.exercises.map((loggedEx, index) => {
            const exerciseDetails = getLoggedExerciseDetails(loggedEx, exercises);
            const stats = getExerciseStats(history, loggedEx.exerciseId, activeWorkout.id);
            const isPr = (set: WorkoutSet) => isWorkingSet(set) && stats.bestOneRepMax > 0 && estimateOneRepMax(set.weight, set.reps) > stats.bestOneRepMax + 0.001;
            const hasPr = loggedEx.sets.some(isPr);
            const planned = workSets(loggedEx.sets);
            const equipment = exercises.find(exercise => exercise.id === loggedEx.exerciseId)?.equipment ?? '';
            // Gone once a set is ticked, because swapping starts the sets again.
            const backup = loggedEx.sets.every(isOpenSet)
              && !activeWorkout.exercises.some(exercise => exercise.exerciseId === loggedEx.backup?.exerciseId)
              ? loggedEx.backup
              : undefined;
            const suggestion = activeWorkout.isEditingPast || activeWorkout.deload
              ? null
              : suggestWeight(getExerciseEntries(history, loggedEx.exerciseId, activeWorkout.id), loggedEx.target, equipment);
            const showsSuggestion = suggestion !== null && planned.some(set => isOpenSet(set) && suggestionChanges(suggestion, set));
            const nextSet = planned.find(isOpenSet) ?? planned.at(-1);
            const lastTopSet = [...stats.lastSets].sort((a, b) => estimateOneRepMax(b.weight, b.reps) - estimateOneRepMax(a.weight, a.reps))[0];

            return (
              <div key={loggedEx.id} className="bg-surface border border-line rounded-2xl overflow-hidden shadow-plate">
                {/* Exercise Header */}
                <div className="flex justify-between items-center gap-2 p-4 border-b border-line bg-surface-2">
                  <h3 className="font-display font-bold text-brand text-lg uppercase tracking-wide min-w-0 truncate">
                    <Link to={`/exercises/${encodeURIComponent(loggedEx.exerciseId)}`} title="Records and past workouts" className="hover:underline">
                      {index + 1}. {exerciseDetails.name}
                      <TrendingUp size={14} className="inline ml-1.5" />
                    </Link>
                  </h3>
                  <div className="flex items-center gap-0.5 shrink-0">
                    {hasPr && (
                      <span className="flex items-center gap-1 text-xs font-bold uppercase tracking-wide text-brand bg-brand/10 border border-brand/30 px-2 py-0.5 rounded-full mr-1">
                        <Trophy size={12} /> PR
                      </span>
                    )}
                    <button
                      onClick={() => moveExercise(loggedEx.id, -1)}
                      disabled={index === 0}
                      aria-label="Move up"
                      title="Move up"
                      className="text-faint hover:text-ink p-1.5 transition-colors cursor-pointer disabled:opacity-30 disabled:cursor-default"
                    >
                      <ArrowUp size={17} />
                    </button>
                    <button
                      onClick={() => moveExercise(loggedEx.id, 1)}
                      disabled={index === activeWorkout.exercises.length - 1}
                      aria-label="Move down"
                      title="Move down"
                      className="text-faint hover:text-ink p-1.5 transition-colors cursor-pointer disabled:opacity-30 disabled:cursor-default"
                    >
                      <ArrowDown size={17} />
                    </button>
                    <button
                      onClick={() => { rememberPlace(); setReplacingId(loggedEx.id); }}
                      aria-label="Swap exercise"
                      title="Swap exercise"
                      className="text-faint hover:text-brand p-1.5 transition-colors cursor-pointer"
                    >
                      <Repeat size={17} />
                    </button>
                    <button 
                      onClick={() => removeExercise(loggedEx.id)}
                      aria-label="Remove exercise"
                      title="Remove exercise"
                      className="text-faint hover:text-danger p-1.5 transition-colors cursor-pointer"
                    >
                      <Trash2 size={17} />
                    </button>
                  </div>
                </div>

                {formatTarget(planned.length, loggedEx.target) && (
                  <div className="px-4 py-2 text-sm text-ink border-b border-line bg-brand/5">
                    <span className="text-xs font-semibold uppercase tracking-wide text-brand mr-2">Target</span>
                    {formatTarget(planned.length, loggedEx.target)}
                  </div>
                )}

                {backup && (
                  <button
                    onClick={() => swapWithBackup(loggedEx.id)}
                    className="w-full flex items-center gap-2 px-4 py-2.5 text-sm text-left text-ink border-b border-line hover:bg-brand/5 transition-colors cursor-pointer"
                  >
                    <Repeat size={15} className="text-brand shrink-0" />
                    <span><span className="text-muted">{loggedEx.isBackup ? 'Back to' : 'Machine taken?'}</span> <span className="capitalize">{backup.name}</span></span>
                  </button>
                )}

                {showsSuggestion && (
                  <SuggestionStrip
                    suggestion={suggestion}
                    isMachine={weightConvention(equipment, exerciseDetails.name).kind === 'plain'}
                    onUse={() => applyWeight(loggedEx.id, suggestion.weight, suggestion.kind === 'increase' ? suggestion.reps.lower : undefined)}
                  />
                )}

                <ExerciseGuide
                  exerciseId={loggedEx.exerciseId}
                  name={exerciseDetails.name}
                  steps={exercises.find(exercise => exercise.id === loggedEx.exerciseId)?.steps}
                />

                {/* Previous performance */}
                <div className="flex items-center justify-between gap-2 px-4 py-2 text-xs text-muted border-b border-line">
                  {lastTopSet ? (
                    <span>Last: <span className="font-mono text-ink">{formatNumber(lastTopSet.weight, 2)} kg × {lastTopSet.reps}</span></span>
                  ) : (
                    <span className="text-faint">First time logging this</span>
                  )}
                  {stats.bestOneRepMax > 0 && (
                    <span>Best e1RM <span className="font-mono text-ink">{Math.round(stats.bestOneRepMax)} kg</span></span>
                  )}
                </div>

                {/* Sets Table */}
                <div className="p-4">
                  <WeightNote exerciseId={loggedEx.exerciseId} name={exerciseDetails.name} equipment={equipment} weight={nextSet?.weight ?? 0} key={loggedEx.exerciseId} />
                  <div className="grid grid-cols-[auto_1fr_1fr_auto] gap-4 mb-2 px-2 text-xs font-medium text-muted uppercase tracking-wider">
                    <div className="w-8 text-center">Set</div>
                    <div className="text-center">kg</div>
                    <div className="text-center">Reps</div>
                    <div className="w-10 text-center"><Check size={14} className="mx-auto" /></div>
                  </div>

                  <div className="space-y-2">
                    {loggedEx.sets.map(set => {
                      const setIsPr = isPr(set);
                      // Warm-ups have no number, so set 1 is always the first real one.
                      const label = set.warmup ? 'W' : String(planned.indexOf(set) + 1);
                      let setRowClasses = 'bg-canvas border border-transparent';
                      if (setIsPr) {
                        setRowClasses = 'bg-brand/10 border border-brand/40';
                      } else if (set.completed) {
                        setRowClasses = 'bg-ok/10 border border-ok/30';
                      } else if (set.missed) {
                        setRowClasses = 'bg-danger/10 border border-danger/30';
                      }
                      return (
                      <div 
                        key={set.id} 
                        className={`grid grid-cols-[auto_1fr_1fr_auto] gap-4 items-center p-2 rounded-lg transition-colors ${setRowClasses}`}
                      >
                        <div className="w-8 text-center font-medium text-muted flex items-center justify-center gap-1">
                          <button 
                            onClick={() => removeSet(loggedEx.id, set.id)}
                            aria-label={`Delete set ${label}`}
                            title="Delete set"
                            className="text-faint hover:text-danger cursor-pointer"
                          >
                            <X size={12} />
                          </button>
                          <button
                            type="button"
                            onClick={() => toggleWarmup(loggedEx.id, set.id)}
                            title={set.warmup ? 'Warm-up: not counted. Tap to count it.' : 'Mark as warm-up'}
                            aria-label={set.warmup ? 'Warm-up. Count it as a normal set' : `Set ${label}. Mark as warm-up`}
                            className={`min-w-4 cursor-pointer hover:text-brand transition-colors ${set.warmup ? 'text-brand font-bold' : ''}`}
                          >
                            {label}
                          </button>
                        </div>
                        
                        <input
                          type="number"
                          value={set.weight || ''}
                          onChange={(e) => updateSet(loggedEx.id, set.id, { weight: parseFloat(e.target.value) || 0 })}
                          className="w-full bg-surface border border-line rounded-md py-2 text-center text-ink font-mono focus:outline-none focus:border-brand focus:ring-1 focus:ring-brand"
                          placeholder="0"
                        />
                        
                        <input
                          type="number"
                          value={set.reps || ''}
                          onChange={(e) => updateSet(loggedEx.id, set.id, { reps: parseInt(e.target.value) || 0 })}
                          className="w-full bg-surface border border-line rounded-md py-2 text-center text-ink font-mono focus:outline-none focus:border-brand focus:ring-1 focus:ring-brand"
                          placeholder="0"
                        />
                        
                        <div className="relative w-10 h-10 justify-self-center">
                          {setIsPr && (
                            <span className="absolute -top-1.5 -right-1.5 text-brand" title="New estimated 1RM record">
                              <Trophy size={14} />
                            </span>
                          )}
                          <button
                            onClick={() => handleToggleSet(loggedEx.id, set, loggedEx.target?.restSeconds)}
                            aria-label={set.completed ? 'Set done' : set.missed ? 'Set missed' : 'Mark set'}
                            title={set.missed ? 'Missed: not counted' : undefined}
                            className={`w-10 h-10 rounded-md flex items-center justify-center transition-colors cursor-pointer ${
                              set.completed 
                                ? 'bg-ok text-white shadow-plate' 
                                : set.missed
                                  ? 'bg-danger/80 text-white'
                                  : 'bg-surface border border-line text-muted hover:bg-surface-2'
                            }`}
                          >
                            {set.missed ? <X size={20} /> : <Check size={20} />}
                          </button>
                        </div>
                      </div>
                      );
                    })}
                  </div>

                  <div className="grid grid-cols-2 gap-2 mt-4">
                    <button
                      onClick={() => addWarmup(loggedEx.id)}
                      className="py-2 border border-dashed border-line text-muted rounded-lg hover:bg-canvas hover:text-ink transition-colors text-sm font-medium flex items-center justify-center gap-2 cursor-pointer"
                    >
                      <Flame size={16} /> Add warm-up
                    </button>
                    <button
                      onClick={() => addSet(loggedEx.id)}
                      className="py-2 border border-dashed border-line text-muted rounded-lg hover:bg-canvas hover:text-ink transition-colors text-sm font-medium flex items-center justify-center gap-2 cursor-pointer"
                    >
                      <Plus size={16} /> Add Set
                    </button>
                  </div>
                  {loggedEx.sets.some(set => set.missed) && (
                    <p className="text-xs text-faint mt-2 text-center">Red sets were missed and don't count. Tap one again to undo.</p>
                  )}
                </div>
              </div>
            );
          })
        )}
      </div>

      {/* Bottom Actions */}
      <div className="mt-6 space-y-3">
        <button
          onClick={() => { rememberPlace(); setIsAddingExercise(true); }}
          className="w-full bg-brand/10 text-brand border border-brand/20 hover:bg-brand/20 py-3 rounded-xl font-bold flex items-center justify-center gap-2 transition-colors cursor-pointer"
        >
          <Plus size={20} /> Add Exercise
        </button>

        {activeWorkout.exercises.length > 0 && !activeWorkout.isEditingPast && (
          <button
            onClick={handleSaveAsRoutine}
            className="w-full border border-line text-muted hover:text-ink hover:border-brand/40 py-3 rounded-xl font-semibold text-sm flex items-center justify-center gap-2 transition-colors cursor-pointer"
          >
            <ClipboardList size={18} /> Save as routine
          </button>
        )}
        
        <button
          onClick={() => setShowCancelConfirm(true)}
          className="w-full py-3 text-danger hover:bg-danger/10 rounded-xl font-medium text-sm transition-colors cursor-pointer"
        >
          {activeWorkout.isEditingPast ? 'Discard Changes' : 'Cancel Workout'}
        </button>
      </div>

      {restEndsAt !== null && restRemaining > 0 && (
        <RestTimer remaining={restRemaining} total={currentRestTotal} onAdjust={adjustRest} onSkip={skipRest} />
      )}
    </div>
  );
};

export default WorkoutLogger;
