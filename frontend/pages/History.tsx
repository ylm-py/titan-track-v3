import React from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { Trash2, Edit2, Calendar, Clock, Dumbbell, Share2 } from 'lucide-react';
import { useAppContext } from '../context/AppContext';
import { useExerciseCatalog } from '../context/ExerciseCatalogContext';
import { getLoggedExerciseDetails, isWorkingSet, workSets } from '../utils/exercises';
import { shareWorkout } from '../services/share';
import { WorkoutSession } from '../types';

const HistoryPage: React.FC = () => {
  const { history, deleteWorkoutFromHistory, editPastWorkout, activeWorkout } = useAppContext();
  const { exercises } = useExerciseCatalog();
  const navigate = useNavigate();
  const [toast, setToast] = React.useState<string | null>(null);

  const showToast = (message: string) => {
    setToast(message);
    window.setTimeout(() => setToast(null), 2600);
  };

  const handleShare = async (session: WorkoutSession) => {
    const result = await shareWorkout(session, exercises);
    if (result === 'copied') showToast('Summary copied to clipboard');
    else if (result === 'unsupported') showToast('Sharing is not supported on this device');
  };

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
    <div className="flex flex-col space-y-6 stagger">
      {toast && (
        <div className="fixed bottom-[calc(6rem+env(safe-area-inset-bottom))] md:bottom-6 left-1/2 -translate-x-1/2 z-50 bg-ink text-canvas text-sm font-medium px-4 py-2.5 rounded-xl shadow-plate animate-pop-in">
          {toast}
        </div>
      )}
      <header>
        <h1 className="font-display text-3xl font-extrabold text-ink mb-2 uppercase tracking-tight">Workout History</h1>
        <p className="text-muted text-sm">Review, edit, or delete your past sessions.</p>
      </header>

      <div className="pb-4 space-y-4">
        {history.length === 0 ? (
          <div className="text-center py-12 text-muted">
            <Dumbbell className="mx-auto mb-4 opacity-50" size={48} />
            <p>No workouts logged yet.</p>
          </div>
        ) : (
          history.map(session => (
            <div key={session.id} className="bg-surface border border-line rounded-2xl p-5 shadow-plate">
              <div className="flex justify-between items-start mb-4">
                <div>
                  <h3 className="font-display text-lg font-bold text-ink uppercase tracking-wide">{session.name}</h3>
                  <div className="flex items-center gap-4 text-sm text-muted mt-1.5">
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
                    onClick={() => handleShare(session)}
                    className="p-2 bg-canvas text-ink rounded-lg hover:bg-surface-2 transition-colors border border-line cursor-pointer"
                    title="Share Workout"
                  >
                    <Share2 size={16} />
                  </button>
                  <button 
                    onClick={() => handleEdit(session)} 
                    className="p-2 bg-canvas text-brand rounded-lg hover:bg-surface-2 transition-colors border border-line cursor-pointer"
                    title="Edit Workout"
                  >
                    <Edit2 size={16} />
                  </button>
                  <button 
                    onClick={() => handleDelete(session.id)} 
                    className="p-2 bg-canvas text-danger rounded-lg hover:bg-surface-2 transition-colors border border-line cursor-pointer"
                    title="Delete Workout"
                  >
                    <Trash2 size={16} />
                  </button>
                </div>
              </div>
              
              <div className="space-y-2 mt-4 pt-4 border-t border-line">
                {session.exercises.map(ex => {
                  const exDetails = getLoggedExerciseDetails(ex, exercises);
                  const completedSets = ex.sets.filter(isWorkingSet).length;
                  const plannedSets = workSets(ex.sets).length;
                  return (
                    <div key={ex.id} className="text-sm flex justify-between items-center">
                      <Link to={`/exercises/${encodeURIComponent(ex.exerciseId)}`} className="text-muted font-medium hover:text-brand transition-colors">
                        {plannedSets}x {exDetails.name}
                      </Link>
                      <span className={`text-xs px-2 py-0.5 rounded-full ${completedSets === plannedSets ? 'bg-ok/10 text-ok' : 'bg-surface-2 text-muted'}`}>
                        {completedSets}/{plannedSets} sets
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
