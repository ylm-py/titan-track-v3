import React, { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { Plus, Check, X, Trash2, ChevronLeft, Save, Trophy, ClipboardList } from 'lucide-react';
import { useAppContext } from '../context/AppContext';
import { useExerciseCatalog } from '../context/ExerciseCatalogContext';
import { getLoggedExerciseDetails, getExerciseStats, estimateOneRepMax } from '../utils/exercises';
import ExerciseBrowser from '../components/ExerciseBrowser';
import type { Exercise } from '../types';

const WorkoutLogger: React.FC = () => {
  const { 
    activeWorkout, 
    history,
    addExerciseToWorkout, 
    updateSet, 
    addSet, 
    removeSet, 
    removeExercise, 
    finishWorkout, 
    cancelWorkout,
    saveActiveAsTemplate
  } = useAppContext();
  const { exercises } = useExerciseCatalog();
  const navigate = useNavigate();

  const [isAddingExercise, setIsAddingExercise] = useState(false);
  const [elapsedTime, setElapsedTime] = useState(0);
  const [showCancelConfirm, setShowCancelConfirm] = useState(false);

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
      <div className="h-full flex flex-col items-center justify-center text-center space-y-4">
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
    <div className="h-full flex flex-col pb-20 md:pb-0 relative">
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

      {/* Exercises List */}
      <div className="flex-1 overflow-y-auto space-y-6">
        {activeWorkout.exercises.length === 0 ? (
          <div className="text-center py-12 text-faint">
            <p>No exercises added yet.</p>
            <p className="text-sm mt-1">Tap the button below to start.</p>
          </div>
        ) : (
          activeWorkout.exercises.map((loggedEx, index) => {
            const exerciseDetails = getLoggedExerciseDetails(loggedEx, exercises);
            const stats = getExerciseStats(history, loggedEx.exerciseId, activeWorkout.id);
            const hasPr = loggedEx.sets.some(set => set.completed && stats.bestOneRepMax > 0 && estimateOneRepMax(set.weight, set.reps) > stats.bestOneRepMax);
            const lastTopSet = [...stats.lastSets].sort((a, b) => estimateOneRepMax(b.weight, b.reps) - estimateOneRepMax(a.weight, a.reps))[0];

            return (
              <div key={loggedEx.id} className="bg-surface border border-line rounded-2xl overflow-hidden shadow-plate">
                {/* Exercise Header */}
                <div className="flex justify-between items-center gap-2 p-4 border-b border-line bg-surface-2">
                  <h3 className="font-display font-bold text-brand text-lg uppercase tracking-wide min-w-0 truncate">
                    {index + 1}. {exerciseDetails.name}
                  </h3>
                  <div className="flex items-center gap-2 shrink-0">
                    {hasPr && (
                      <span className="flex items-center gap-1 text-xs font-bold uppercase tracking-wide text-brand bg-brand/10 border border-brand/30 px-2 py-0.5 rounded-full">
                        <Trophy size={12} /> PR
                      </span>
                    )}
                    <button 
                      onClick={() => removeExercise(loggedEx.id)}
                      className="text-faint hover:text-danger p-1 transition-colors cursor-pointer"
                    >
                      <Trash2 size={18} />
                    </button>
                  </div>
                </div>

                {/* Previous performance */}
                <div className="flex items-center justify-between gap-2 px-4 py-2 text-xs text-muted border-b border-line">
                  {lastTopSet ? (
                    <span>Last: <span className="font-mono text-ink">{lastTopSet.weight}kg × {lastTopSet.reps}</span></span>
                  ) : (
                    <span className="text-faint">First time logging this</span>
                  )}
                  {stats.bestOneRepMax > 0 && (
                    <span>Best e1RM <span className="font-mono text-ink">{Math.round(stats.bestOneRepMax)}kg</span></span>
                  )}
                </div>

                {/* Sets Table */}
                <div className="p-4">
                  <div className="grid grid-cols-[auto_1fr_1fr_auto] gap-4 mb-2 px-2 text-xs font-medium text-muted uppercase tracking-wider">
                    <div className="w-8 text-center">Set</div>
                    <div className="text-center">kg</div>
                    <div className="text-center">Reps</div>
                    <div className="w-10 text-center"><Check size={14} className="mx-auto" /></div>
                  </div>

                  <div className="space-y-2">
                    {loggedEx.sets.map((set, setIndex) => {
                      const setIsPr = set.completed && stats.bestOneRepMax > 0 && estimateOneRepMax(set.weight, set.reps) > stats.bestOneRepMax;
                      let setRowClasses = 'bg-canvas border border-transparent';
                      if (setIsPr) {
                        setRowClasses = 'bg-brand/10 border border-brand/40';
                      } else if (set.completed) {
                        setRowClasses = 'bg-ok/10 border border-ok/30';
                      }
                      return (
                      <div 
                        key={set.id} 
                        className={`grid grid-cols-[auto_1fr_1fr_auto] gap-4 items-center p-2 rounded-lg transition-colors ${setRowClasses}`}
                      >
                        <div className="w-8 text-center font-medium text-muted flex items-center justify-center gap-1">
                          <button 
                            onClick={() => removeSet(loggedEx.id, set.id)}
                            className="text-faint hover:text-danger cursor-pointer"
                          >
                            <X size={12} />
                          </button>
                          {setIndex + 1}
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
                            onClick={() => updateSet(loggedEx.id, set.id, { completed: !set.completed })}
                            className={`w-10 h-10 rounded-md flex items-center justify-center transition-colors cursor-pointer ${
                              set.completed 
                                ? 'bg-ok text-white shadow-plate' 
                                : 'bg-surface border border-line text-muted hover:bg-surface-2'
                            }`}
                          >
                            <Check size={20} />
                          </button>
                        </div>
                      </div>
                      );
                    })}
                  </div>

                  <button
                    onClick={() => addSet(loggedEx.id)}
                    className="w-full mt-4 py-2 border border-dashed border-line text-muted rounded-lg hover:bg-canvas hover:text-ink transition-colors text-sm font-medium flex items-center justify-center gap-2 cursor-pointer"
                  >
                    <Plus size={16} /> Add Set
                  </button>
                </div>
              </div>
            );
          })
        )}
      </div>

      {/* Bottom Actions */}
      <div className="mt-6 space-y-3">
        <button
          onClick={() => setIsAddingExercise(true)}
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
    </div>
  );
};

export default WorkoutLogger;
