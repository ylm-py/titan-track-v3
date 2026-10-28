import React from 'react';
import { useNavigate } from 'react-router-dom';
import { Trash2, Edit2, Calendar, Clock, Dumbbell } from 'lucide-react';
import { useAppContext } from '../context/AppContext';
import { useExerciseCatalog } from '../context/ExerciseCatalogContext';
import { getLoggedExerciseDetails } from '../utils/exercises';
import { WorkoutSession } from '../types';

const HistoryPage: React.FC = () => {
  const { history, deleteWorkoutFromHistory, editPastWorkout, activeWorkout } = useAppContext();
  const { exercises } = useExerciseCatalog();
  const navigate = useNavigate();

  const handleEdit = (session: WorkoutSession) => {
    if (activeWorkout) {
      if (!window.confirm("You have an active workout. Discard it to edit this past workout?")) {
        return;
      }
    }
    editPastWorkout(session);
    navigate('/workout');
  };

  const handleDelete = (sessionId: string) => {
    if (window.confirm("Are you sure you want to delete this workout? This action cannot be undone.")) {
      deleteWorkoutFromHistory(sessionId);
    }
  };

  return (
    <div className="h-full flex flex-col space-y-6 animate-in fade-in duration-300">
      <header>
        <h1 className="text-2xl font-bold text-white mb-2">Workout History</h1>
        <p className="text-slate-400 text-sm">Review, edit, or delete your past sessions.</p>
      </header>

      <div className="flex-1 overflow-y-auto pb-4 space-y-4">
        {history.length === 0 ? (
          <div className="text-center py-12 text-slate-400">
            <Dumbbell className="mx-auto mb-4 opacity-50" size={48} />
            <p>No workouts logged yet.</p>
          </div>
        ) : (
          history.map(session => (
            <div key={session.id} className="bg-dark-surface border border-dark-border rounded-2xl p-5">
              <div className="flex justify-between items-start mb-4">
                <div>
                  <h3 className="text-lg font-bold text-white">{session.name}</h3>
                  <div className="flex items-center gap-4 text-sm text-slate-400 mt-1.5">
                    <span className="flex items-center gap-1.5">
                      <Calendar size={14} /> 
                      {new Date(session.date).toLocaleDateString(undefined, { weekday: 'short', month: 'short', day: 'numeric' })}
                    </span>
                    <span className="flex items-center gap-1.5">
                      <Clock size={14} /> 
                      {session.durationMinutes} min
                    </span>
                  </div>
                </div>
                <div className="flex gap-2">
                  <button 
                    onClick={() => handleEdit(session)} 
                    className="p-2 bg-dark-bg text-brand-light rounded-lg hover:bg-slate-800 transition-colors border border-dark-border"
                    title="Edit Workout"
                  >
                    <Edit2 size={16} />
                  </button>
                  <button 
                    onClick={() => handleDelete(session.id)} 
                    className="p-2 bg-dark-bg text-red-400 rounded-lg hover:bg-slate-800 transition-colors border border-dark-border"
                    title="Delete Workout"
                  >
                    <Trash2 size={16} />
                  </button>
                </div>
              </div>
              
              <div className="space-y-2 mt-4 pt-4 border-t border-dark-border">
                {session.exercises.map(ex => {
                  const exDetails = getLoggedExerciseDetails(ex, exercises);
                  const completedSets = ex.sets.filter(s => s.completed).length;
                  return (
                    <div key={ex.id} className="text-sm flex justify-between items-center">
                      <span className="text-slate-300 font-medium">
                        {ex.sets.length}x {exDetails.name}
                      </span>
                      <span className={`text-xs px-2 py-0.5 rounded-full ${completedSets === ex.sets.length ? 'bg-emerald-900/30 text-emerald-400' : 'bg-slate-800 text-slate-400'}`}>
                        {completedSets}/{ex.sets.length} sets
                      </span>
                    </div>
                  );
                })}
              </div>
            </div>
          ))
        )}
      </div>
    </div>
  );
};

export default HistoryPage;
