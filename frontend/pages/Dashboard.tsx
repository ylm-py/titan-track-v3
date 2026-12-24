import React from 'react';
import { useNavigate } from 'react-router-dom';
import { Play, Plus, History, ChevronRight, Flame, Dumbbell, ClipboardList, Trash2, CloudUpload, CalendarDays, Moon } from 'lucide-react';
import { useAppContext } from '../context/AppContext';
import AnimatedNumber from '../components/AnimatedNumber';
import type { WorkoutTemplate } from '../types';
import { findTodaysWorkout, isWorkingSet, workSets } from '../utils/exercises';
import WorkoutDoneCard from '../components/WorkoutDoneCard';

const Dashboard: React.FC = () => {
  const { profile, history, activeWorkout, templates, program, isGuest, startWorkout, startWorkoutFromTemplate, deleteTemplate } = useAppContext();
  const navigate = useNavigate();

  const recentWorkouts = history.slice(0, 3);
  const totalWorkouts = history.length;
  const totalSets = history.reduce(
    (acc, session) => acc + session.exercises.reduce((sum, ex) => sum + ex.sets.filter(isWorkingSet).length, 0),
    0,
  );
  const weekStart = Date.now() - 7 * 24 * 60 * 60 * 1000;
  const workoutsThisWeek = history.filter(session => new Date(session.date).getTime() >= weekStart).length;

  const todayWeekday = new Date().getDay();
  const todayDay = program?.days.find(day => day.weekday === todayWeekday) ?? null;
  const todayTemplate = todayDay?.templateId
    ? templates.find(template => template.id === todayDay.templateId) ?? null
    : null;
  const todaysWorkout = findTodaysWorkout(history);

  const handleStartEmpty = () => {
    if (activeWorkout) {
      navigate('/workout');
    } else {
      startWorkout('Custom Workout');
      navigate('/workout');
    }
  };

  const handleStartTemplate = (template: WorkoutTemplate) => {
    if (activeWorkout && !window.confirm('Discard your current workout and start this routine?')) {
      return;
    }
    startWorkoutFromTemplate(template);
    navigate('/workout');
  };

  const handleDeleteTemplate = (template: WorkoutTemplate) => {
    if (window.confirm(`Delete the "${template.name}" routine?`)) {
      deleteTemplate(template.id);
    }
  };

  const stats = [
    { label: 'Total Workouts', value: totalWorkouts, icon: Dumbbell },
    { label: 'Sets Logged', value: totalSets, icon: Play },
    { label: 'This Week', value: workoutsThisWeek, icon: Flame },
  ];

  return (
    <div className="space-y-8 stagger">
      {/* Guest upgrade banner */}
      {isGuest && (
        <button
          onClick={() => navigate('/verify-email')}
          className="w-full flex items-center justify-between gap-4 bg-brand/10 border border-brand/30 text-ink p-4 rounded-2xl text-left hover:bg-brand/15 transition-colors cursor-pointer"
        >
          <div className="flex items-center gap-3">
            <div className="bg-brand/20 p-2.5 rounded-xl text-brand">
              <CloudUpload size={20} />
            </div>
            <div>
              <p className="font-semibold text-ink leading-tight">You're in guest mode</p>
              <p className="text-sm text-muted mt-0.5">Create an account to back up and sync your workouts.</p>
            </div>
          </div>
          <ChevronRight className="text-brand shrink-0" />
        </button>
      )}

      {/* Header */}
      <header className="flex justify-between items-end gap-4">
        <div>
          <p className="font-display uppercase tracking-[0.18em] text-brand text-sm font-semibold">Strength Journal</p>
          <h1 className="font-display text-4xl md:text-5xl font-extrabold text-ink leading-[0.95] mt-1">
            Ready to work,<br />{profile?.name.split(' ')[0]}?
          </h1>
          <p className="text-muted mt-2">Log the lift. Earn the number.</p>
        </div>
      </header>

      {/* Stat band — the big-number athletic treatment */}
      <section className="grid grid-cols-3 gap-px bg-line rounded-2xl overflow-hidden border border-line shadow-plate">
        {stats.map(({ label, value, icon: Icon }) => (
          <div key={label} className="bg-surface p-4 md:p-5 flex flex-col gap-1">
            <Icon size={16} className="text-brand" />
            <span className="font-mono text-3xl md:text-4xl font-semibold text-ink tabular-nums leading-none mt-1">
              <AnimatedNumber value={value} />
            </span>
            <span className="text-[11px] uppercase tracking-wide text-faint font-semibold">{label}</span>
          </div>
        ))}
      </section>

      {/* Today's plan */}
      {program && (
        <section>
          <div className="flex justify-between items-center mb-4">
            <h2 className="font-display text-xl font-bold uppercase tracking-wide text-ink">Today's Plan</h2>
            <button onClick={() => navigate('/plan')} className="text-brand text-sm font-semibold hover:underline cursor-pointer">
              View week
            </button>
          </div>
          {todaysWorkout ? (
            <WorkoutDoneCard session={todaysWorkout} />
          ) : todayTemplate ? (
            <button
              onClick={() => handleStartTemplate(todayTemplate)}
              className="w-full flex items-center justify-between bg-surface border border-brand/40 p-5 rounded-2xl hover:border-brand transition-colors shadow-plate group cursor-pointer text-left"
            >
              <div className="flex items-center gap-4 min-w-0">
                <div className="bg-brand/15 text-brand p-3 rounded-xl shrink-0">
                  <CalendarDays size={24} />
                </div>
                <div className="min-w-0">
                  <p className="text-brand text-xs uppercase tracking-wide font-semibold">{program.name}</p>
                  <h3 className="font-display font-bold text-xl uppercase tracking-wide text-ink leading-none mt-0.5 truncate">{todayTemplate.name}</h3>
                  <p className="text-muted text-sm mt-1">{todayTemplate.exercises.length} exercises scheduled</p>
                </div>
              </div>
              <span className="inline-flex items-center gap-1.5 bg-brand text-on-brand font-display font-bold uppercase tracking-wide text-sm px-4 py-2 rounded-xl shrink-0 group-hover:bg-brand-strong transition-colors">
                <Play size={16} className="fill-current" /> Start
              </span>
            </button>
          ) : (
            <button
              onClick={() => navigate('/plan')}
              className="w-full flex items-center gap-4 bg-surface border border-line p-5 rounded-2xl hover:border-brand/40 transition-colors cursor-pointer text-left"
            >
              <div className="bg-cool/15 text-cool p-3 rounded-xl">
                <Moon size={24} />
              </div>
              <div>
                <h3 className="font-display font-bold text-xl uppercase tracking-wide text-ink leading-none">Rest day</h3>
                <p className="text-muted text-sm mt-1">No session scheduled today. Recover and refuel.</p>
              </div>
            </button>
          )}
        </section>
      )}

      {/* Quick Actions */}
      <section>
        <h2 className="font-display text-xl font-bold uppercase tracking-wide text-ink mb-4">Quick Start</h2>
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <button
            onClick={handleStartEmpty}
            className="flex items-center justify-between bg-brand hover:bg-brand-strong text-on-brand p-5 rounded-2xl transition-colors shadow-plate group cursor-pointer"
          >
            <div className="flex items-center gap-4">
              <div className="bg-on-brand/20 p-3 rounded-xl">
                <Plus size={24} />
              </div>
              <div className="text-left">
                <h3 className="font-display font-bold text-xl uppercase tracking-wide leading-none">Empty Workout</h3>
                <p className="text-on-brand/80 text-sm mt-1">Build from scratch</p>
              </div>
            </div>
            <ChevronRight className="opacity-60 group-hover:translate-x-1 transition-transform" />
          </button>

          {activeWorkout && (
            <button
              onClick={() => navigate('/workout')}
              className="flex items-center justify-between bg-ok hover:brightness-110 text-white p-5 rounded-2xl transition-all shadow-plate group cursor-pointer"
            >
              <div className="flex items-center gap-4">
                <div className="bg-white/20 p-3 rounded-xl">
                  <Play size={24} className="fill-current" />
                </div>
                <div className="text-left">
                  <h3 className="font-display font-bold text-xl uppercase tracking-wide leading-none">Resume</h3>
                  <p className="text-white/80 text-sm mt-1">{activeWorkout.name}</p>
                </div>
              </div>
              <ChevronRight className="opacity-60 group-hover:translate-x-1 transition-transform" />
            </button>
          )}
        </div>
      </section>

      {/* Routines */}
      <section>
        <div className="flex justify-between items-center mb-4">
          <h2 className="font-display text-xl font-bold uppercase tracking-wide text-ink">Routines</h2>
        </div>

        {templates.length === 0 ? (
          <div className="bg-surface border border-line rounded-2xl p-6 text-center">
            <ClipboardList className="mx-auto text-faint mb-3" size={32} />
            <p className="text-muted font-medium">No routines yet.</p>
            <p className="text-sm text-faint mt-1">Build a workout, then save it as a routine to repeat it in one tap.</p>
          </div>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
            {templates.map((template) => (
              <div
                key={template.id}
                className="bg-surface border border-line rounded-xl p-4 flex items-center justify-between gap-3 hover:border-brand/50 transition-colors"
              >
                <button
                  onClick={() => handleStartTemplate(template)}
                  className="flex-1 text-left cursor-pointer min-w-0"
                >
                  <h4 className="font-semibold text-ink truncate">{template.name}</h4>
                  <p className="text-xs text-muted mt-1 font-mono tabular-nums">
                    {template.exercises.length} exercises
                  </p>
                </button>
                <div className="flex items-center gap-1 shrink-0">
                  <button
                    onClick={() => handleStartTemplate(template)}
                    aria-label={`Start ${template.name}`}
                    title="Start routine"
                    className="p-2 rounded-lg bg-brand text-on-brand hover:bg-brand-strong transition-colors cursor-pointer"
                  >
                    <Play size={16} className="fill-current" />
                  </button>
                  <button
                    onClick={() => handleDeleteTemplate(template)}
                    aria-label={`Delete ${template.name}`}
                    title="Delete routine"
                    className="p-2 rounded-lg text-faint hover:text-danger transition-colors cursor-pointer"
                  >
                    <Trash2 size={16} />
                  </button>
                </div>
              </div>
            ))}
          </div>
        )}
      </section>

      {/* Recent Activity */}
      <section>
        <div className="flex justify-between items-center mb-4">
          <h2 className="font-display text-xl font-bold uppercase tracking-wide text-ink">Recent Activity</h2>
          <button onClick={() => navigate('/history')} className="text-brand text-sm font-semibold hover:underline cursor-pointer">
            View All
          </button>
        </div>

        {recentWorkouts.length === 0 ? (
          <div className="bg-surface border border-line rounded-2xl p-8 text-center">
            <History className="mx-auto text-faint mb-3" size={32} />
            <p className="text-muted font-medium">No workouts logged yet.</p>
            <p className="text-sm text-faint mt-1">Start a workout to build your history.</p>
          </div>
        ) : (
          <div className="space-y-3">
            {recentWorkouts.map((session) => (
              <button
                key={session.id}
                onClick={() => navigate('/history')}
                className="w-full text-left bg-surface border border-line rounded-xl p-4 flex items-center justify-between hover:border-brand/50 transition-colors cursor-pointer"
              >
                <div>
                  <h4 className="font-semibold text-ink">{session.name}</h4>
                  <p className="text-xs text-muted mt-1">
                    {new Date(session.date).toLocaleDateString(undefined, { weekday: 'short', month: 'short', day: 'numeric' })} • {session.durationMinutes} min
                  </p>
                </div>
                <div className="text-right">
                  <p className="text-sm font-mono font-medium text-ink tabular-nums">{session.exercises.length} ex</p>
                  <p className="text-xs text-faint mt-1 font-mono tabular-nums">
                    {session.exercises.reduce((acc, ex) => acc + workSets(ex.sets).length, 0)} sets
                  </p>
                </div>
              </button>
            ))}
          </div>
        )}
      </section>
    </div>
  );
};

export default Dashboard;
