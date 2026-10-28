import React from 'react';
import { useNavigate } from 'react-router-dom';
import { Play, Plus, History, ChevronRight, Flame } from 'lucide-react';
import { useAppContext } from '../context/AppContext';

const Dashboard: React.FC = () => {
  const { profile, history, activeWorkout, startWorkout } = useAppContext();
  const navigate = useNavigate();

  const recentWorkouts = history.slice(0, 3);

  const handleStartEmpty = () => {
    if (activeWorkout) {
      navigate('/workout');
    } else {
      startWorkout('Custom Workout');
      navigate('/workout');
    }
  };

  return (
    <div className="space-y-8 animate-in fade-in duration-500">
      {/* Header */}
      <header className="flex justify-between items-center">
        <div>
          <h1 className="text-2xl md:text-3xl font-bold text-white">
            Ready to crush it, {profile?.name.split(' ')[0]}?
          </h1>
          <p className="text-slate-400 mt-1">Let's get those gains today.</p>
        </div>
        <div className="w-12 h-12 bg-dark-surface rounded-full flex items-center justify-center border border-dark-border">
          <Flame className="text-orange-500" size={24} />
        </div>
      </header>

      {/* Quick Actions */}
      <section>
        <h2 className="text-lg font-semibold text-white mb-4">Quick Start</h2>
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <button
            onClick={handleStartEmpty}
            className="flex items-center justify-between bg-brand hover:bg-brand-dark text-white p-4 rounded-2xl transition-colors shadow-lg shadow-brand/20 group"
          >
            <div className="flex items-center gap-4">
              <div className="bg-white/20 p-3 rounded-xl">
                <Plus size={24} />
              </div>
              <div className="text-left">
                <h3 className="font-bold text-lg">Empty Workout</h3>
                <p className="text-blue-100 text-sm">Build from scratch</p>
              </div>
            </div>
            <ChevronRight className="opacity-50 group-hover:opacity-100 transition-opacity" />
          </button>

          {activeWorkout && (
            <button
              onClick={() => navigate('/workout')}
              className="flex items-center justify-between bg-emerald-600 hover:bg-emerald-700 text-white p-4 rounded-2xl transition-colors shadow-lg shadow-emerald-600/20 group"
            >
              <div className="flex items-center gap-4">
                <div className="bg-white/20 p-3 rounded-xl">
                  <Play size={24} className="fill-current" />
                </div>
                <div className="text-left">
                  <h3 className="font-bold text-lg">Resume Workout</h3>
                  <p className="text-emerald-100 text-sm">{activeWorkout.name}</p>
                </div>
              </div>
              <ChevronRight className="opacity-50 group-hover:opacity-100 transition-opacity" />
            </button>
          )}
        </div>
      </section>

      <section>
        <h2 className="text-lg font-semibold text-white mb-4">Exercise Library</h2>
        <button
          onClick={() => navigate('/exercises')}
          className="flex items-center gap-2 py-3 text-brand-light font-medium"
        >
          Browse exercises <ChevronRight size={18} />
        </button>
      </section>

      {/* Recent Activity */}
      <section>
        <div className="flex justify-between items-center mb-4">
          <h2 className="text-lg font-semibold text-white">Recent Activity</h2>
          <button onClick={() => navigate('/history')} className="text-brand-light text-sm font-medium hover:underline">
            View All
          </button>
        </div>
        
        {recentWorkouts.length === 0 ? (
          <div className="bg-dark-surface border border-dark-border rounded-2xl p-8 text-center">
            <History className="mx-auto text-slate-500 mb-3" size={32} />
            <p className="text-slate-400">No workouts logged yet.</p>
            <p className="text-sm text-slate-500 mt-1">Start a workout to see your history here.</p>
          </div>
        ) : (
          <div className="space-y-3">
            {recentWorkouts.map((session) => (
              <div key={session.id} className="bg-dark-surface border border-dark-border rounded-xl p-4 flex items-center justify-between">
                <div>
                  <h4 className="font-medium text-white">{session.name}</h4>
                  <p className="text-xs text-slate-400 mt-1">
                    {new Date(session.date).toLocaleDateString(undefined, { weekday: 'short', month: 'short', day: 'numeric' })} • {session.durationMinutes} min
                  </p>
                </div>
                <div className="text-right">
                  <p className="text-sm font-medium text-slate-300">{session.exercises.length} exercises</p>
                  <p className="text-xs text-slate-500 mt-1">
                    {session.exercises.reduce((acc, ex) => acc + ex.sets.length, 0)} sets
                  </p>
                </div>
              </div>
            ))}
          </div>
        )}
      </section>
    </div>
  );
};

export default Dashboard;
