import React from 'react';
import { useNavigate } from 'react-router-dom';
import { CheckCircle2, ChevronRight } from 'lucide-react';
import type { WorkoutSession } from '../types';
import { isWorkingSet } from '../utils/exercises';

// Shown in place of "today's session" once a workout has been logged today.
const WorkoutDoneCard: React.FC<{ session: WorkoutSession }> = ({ session }) => {
  const navigate = useNavigate();
  const sets = session.exercises.reduce((sum, exercise) => sum + exercise.sets.filter(isWorkingSet).length, 0);

  return (
    <button
      onClick={() => navigate('/history')}
      className="w-full flex items-center justify-between gap-4 bg-ok/10 border border-ok/40 p-5 rounded-2xl hover:border-ok transition-colors cursor-pointer text-left"
    >
      <div className="flex items-center gap-4 min-w-0">
        <div className="bg-ok/20 text-ok p-3 rounded-xl shrink-0">
          <CheckCircle2 size={24} />
        </div>
        <div className="min-w-0">
          <p className="text-ok text-xs uppercase tracking-wide font-semibold">Workout done</p>
          <h3 className="font-display font-bold text-xl uppercase tracking-wide text-ink leading-none mt-0.5 truncate">{session.name}</h3>
          <p className="text-muted text-sm mt-1">{sets} sets · {session.durationMinutes} min · recover and refuel</p>
        </div>
      </div>
      <ChevronRight size={20} className="text-muted shrink-0" />
    </button>
  );
};

export default WorkoutDoneCard;
