import React, { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { Plus, Check, X, Trash2, ChevronLeft, Save } from 'lucide-react';
import { useAppContext } from '../context/AppContext';
import { useExerciseCatalog } from '../context/ExerciseCatalogContext';
import { getLoggedExerciseDetails } from '../utils/exercises';
import ExerciseBrowser from '../components/ExerciseBrowser';
import type { Exercise } from '../types';

const WorkoutLogger: React.FC = () => {
  const { 
    activeWorkout, 
    addExerciseToWorkout, 
    updateSet, 
    addSet, 
    removeSet, 
    removeExercise, 
    finishWorkout, 
    cancelWorkout 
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
        <p className="text-slate-400">No active workout.</p>
        <button 
          onClick={() => navigate('/')}
          className="bg-brand text-white px-6 py-2 rounded-lg font-medium"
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

  // --- Add Exercise Modal/View ---
  if (isAddingExercise) {
    return (
      <div className="space-y-4">
        <header className="flex items-center gap-4 mb-6">
          <button aria-label="Back to workout" title="Back to workout" onClick={() => setIsAddingExercise(false)} className="p-2 bg-dark-surface rounded-full text-slate-300 hover:text-white">
            <ChevronLeft size={24} />
          </button>
          <h1 className="text-xl font-bold text-white">Add Exercise</h1>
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
          <div className="bg-dark-surface border border-dark-border p-6 rounded-2xl max-w-sm w-full shadow-2xl">
            <h3 className="text-xl font-bold text-white mb-2">Cancel Workout?</h3>
            <p className="text-slate-400 mb-6">
              {activeWorkout.isEditingPast 
                ? 'Discard changes to this workout? The original will remain in your history.' 
                : 'Are you sure you want to cancel? No data will be saved.'}
            </p>
            <div className="flex gap-3">
              <button 
                onClick={() => setShowCancelConfirm(false)} 
                className="flex-1 py-2.5 rounded-xl font-medium bg-dark-bg border border-dark-border text-white hover:bg-slate-800 transition-colors"
              >
                No, Resume
              </button>
              <button 
                onClick={confirmCancel} 
                className="flex-1 py-2.5 rounded-xl font-medium bg-red-500 hover:bg-red-600 text-white transition-colors"
              >
                Yes, Cancel
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Header */}
      <header className="flex justify-between items-center mb-6 sticky top-0 bg-dark-bg/90 backdrop-blur-md py-4 z-10">
        <div>
          <h1 className="text-xl font-bold text-white">{activeWorkout.name}</h1>
          <p className="text-brand-light font-mono text-sm">
            {activeWorkout.isEditingPast 
              ? `${activeWorkout.durationMinutes} min (Editing)` 
              : formatTime(elapsedTime)}
          </p>
        </div>
        <button 
          onClick={handleFinish}
          className="bg-emerald-600 hover:bg-emerald-700 text-white px-4 py-2 rounded-lg font-medium text-sm flex items-center gap-2 transition-colors shadow-lg shadow-emerald-600/20"
        >
          <Save size={16} />
          {activeWorkout.isEditingPast ? 'Save Changes' : 'Finish'}
        </button>
      </header>

      {/* Exercises List */}
      <div className="flex-1 overflow-y-auto space-y-6">
        {activeWorkout.exercises.length === 0 ? (
          <div className="text-center py-12 text-slate-500">
            <p>No exercises added yet.</p>
            <p className="text-sm mt-1">Tap the button below to start.</p>
          </div>
        ) : (
          activeWorkout.exercises.map((loggedEx, index) => {
            const exerciseDetails = getLoggedExerciseDetails(loggedEx, exercises);

            return (
              <div key={loggedEx.id} className="bg-dark-surface border border-dark-border rounded-2xl overflow-hidden">
                {/* Exercise Header */}
                <div className="flex justify-between items-center p-4 border-b border-dark-border bg-slate-800/50">
                  <h3 className="font-bold text-brand-light text-lg">
                    {index + 1}. {exerciseDetails.name}
                  </h3>
                  <button 
                    onClick={() => removeExercise(loggedEx.id)}
                    className="text-slate-500 hover:text-red-400 p-1 transition-colors"
                  >
                    <Trash2 size={18} />
                  </button>
                </div>

                {/* Sets Table */}
                <div className="p-4">
                  <div className="grid grid-cols-[auto_1fr_1fr_auto] gap-4 mb-2 px-2 text-xs font-medium text-slate-400 uppercase tracking-wider">
                    <div className="w-8 text-center">Set</div>
                    <div className="text-center">kg</div>
                    <div className="text-center">Reps</div>
                    <div className="w-10 text-center"><Check size={14} className="mx-auto" /></div>
                  </div>

                  <div className="space-y-2">
                    {loggedEx.sets.map((set, setIndex) => (
                      <div 
                        key={set.id} 
                        className={`grid grid-cols-[auto_1fr_1fr_auto] gap-4 items-center p-2 rounded-lg transition-colors ${
                          set.completed ? 'bg-emerald-900/20 border border-emerald-900/50' : 'bg-dark-bg border border-transparent'
                        }`}
                      >
                        <div className="w-8 text-center font-medium text-slate-400 flex items-center justify-center gap-1">
                          <button 
                            onClick={() => removeSet(loggedEx.id, set.id)}
                            className="text-slate-600 hover:text-red-400"
                          >
                            <X size={12} />
                          </button>
                          {setIndex + 1}
                        </div>
                        
                        <input
                          type="number"
                          value={set.weight || ''}
                          onChange={(e) => updateSet(loggedEx.id, set.id, { weight: parseFloat(e.target.value) || 0 })}
                          className="w-full bg-dark-surface border border-dark-border rounded-md py-2 text-center text-white focus:outline-none focus:border-brand focus:ring-1 focus:ring-brand"
                          placeholder="0"
                        />
                        
                        <input
                          type="number"
                          value={set.reps || ''}
                          onChange={(e) => updateSet(loggedEx.id, set.id, { reps: parseInt(e.target.value) || 0 })}
                          className="w-full bg-dark-surface border border-dark-border rounded-md py-2 text-center text-white focus:outline-none focus:border-brand focus:ring-1 focus:ring-brand"
                          placeholder="0"
                        />
                        
                        <button
                          onClick={() => updateSet(loggedEx.id, set.id, { completed: !set.completed })}
                          className={`w-10 h-10 rounded-md flex items-center justify-center transition-colors ${
                            set.completed 
                              ? 'bg-emerald-500 text-white shadow-lg shadow-emerald-500/30' 
                              : 'bg-dark-surface border border-dark-border text-slate-400 hover:bg-slate-700'
                          }`}
                        >
                          <Check size={20} />
                        </button>
                      </div>
                    ))}
                  </div>

                  <button
                    onClick={() => addSet(loggedEx.id)}
                    className="w-full mt-4 py-2 border border-dashed border-dark-border text-slate-400 rounded-lg hover:bg-dark-bg hover:text-white transition-colors text-sm font-medium flex items-center justify-center gap-2"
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
          className="w-full bg-brand/10 text-brand-light border border-brand/20 hover:bg-brand/20 py-3 rounded-xl font-bold flex items-center justify-center gap-2 transition-colors"
        >
          <Plus size={20} /> Add Exercise
        </button>
        
        <button
          onClick={() => setShowCancelConfirm(true)}
          className="w-full py-3 text-red-400 hover:bg-red-400/10 rounded-xl font-medium text-sm transition-colors"
        >
          {activeWorkout.isEditingPast ? 'Discard Changes' : 'Cancel Workout'}
        </button>
      </div>
    </div>
  );
};

export default WorkoutLogger;
