import React, { useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  CalendarDays, Play, Flame, ChevronLeft, ChevronRight, Sparkles,
  Dumbbell, Moon, Check, Trash2,
} from 'lucide-react';
import { useAppContext } from '../context/AppContext';
import { useExerciseCatalog } from '../context/ExerciseCatalogContext';
import {
  STARTER_PROGRAMS, WEEKDAY_SHORT, WEEKDAY_LABELS,
  buildProgramFromStarter, type StarterProgram,
} from '../utils/starterPrograms';
import { isDeloadOn, templateOn, upcomingChanges } from '../utils/plan';
import type { WorkoutTemplate } from '../types';
import { findTodaysWorkout, localDateKey } from '../utils/exercises';
import WorkoutDoneCard from '../components/WorkoutDoneCard';

const dateKey = localDateKey;

// Monday-first display order mapped to JS getDay() (0 = Sunday).
const WEEK_ORDER = [1, 2, 3, 4, 5, 6, 0];

const Plan: React.FC = () => {
  const {
    program, templates, history, activeWorkout,
    startWorkoutFromTemplate, applyProgram, assignProgramDay, clearProgram,
  } = useAppContext();
  const { exercises: catalog, isLoading: catalogLoading } = useExerciseCatalog();
  const navigate = useNavigate();

  const [toast, setToast] = useState('');
  const [cursor, setCursor] = useState(() => {
    const now = new Date();
    return new Date(now.getFullYear(), now.getMonth(), 1);
  });

  const flash = (message: string) => {
    setToast(message);
    window.setTimeout(() => setToast(''), 2600);
  };

  const todayWeekday = new Date().getDay();
  const todayTemplate = templateOn(program, templates, new Date());
  const changes = program ? upcomingChanges(program, templates) : [];

  const todaysWorkout = findTodaysWorkout(history);

  const handleApplyStarter = (starter: StarterProgram) => {
    if (catalogLoading || catalog.length === 0) {
      flash('Exercises are still loading — try again in a moment.');
      return;
    }
    if (program && !window.confirm(`Replace your current program with "${starter.name}"?`)) return;

    const built = buildProgramFromStarter(starter, catalog);
    applyProgram(built.program, built.templates);
    flash(`${starter.name} is now your program.`);
  };

  const handleStartTemplate = (template: WorkoutTemplate) => {
    if (activeWorkout && !window.confirm('You have an active workout. Discard it and start this one?')) return;
    startWorkoutFromTemplate(template);
    navigate('/workout');
  };

  const handleClear = () => {
    if (window.confirm('Remove your weekly program? Your saved routines are kept.')) {
      clearProgram();
    }
  };

  // Completed-workout calendar dots + current streak.
  const completedDates = useMemo(
    () => new Set(history.map(session => dateKey(new Date(session.date)))),
    [history],
  );

  const streak = useMemo(() => {
    let count = 0;
    const probe = new Date();
    // Allow the streak to "start" today or yesterday so a rest-day morning doesn't reset it.
    if (!completedDates.has(dateKey(probe))) probe.setDate(probe.getDate() - 1);
    while (completedDates.has(dateKey(probe))) {
      count += 1;
      probe.setDate(probe.getDate() - 1);
    }
    return count;
  }, [completedDates]);

  const monthCells = useMemo(() => {
    const year = cursor.getFullYear();
    const month = cursor.getMonth();
    const daysInMonth = new Date(year, month + 1, 0).getDate();
    const leading = (new Date(year, month, 1).getDay() + 6) % 7; // Monday-first offset
    const cells: (Date | null)[] = Array.from({ length: leading }, () => null);
    for (let day = 1; day <= daysInMonth; day += 1) cells.push(new Date(year, month, day));
    return cells;
  }, [cursor]);

  const todayStr = dateKey(new Date());
  const monthLabel = cursor.toLocaleDateString(undefined, { month: 'long', year: 'numeric' });

  const shiftMonth = (delta: number) =>
    setCursor(prev => new Date(prev.getFullYear(), prev.getMonth() + delta, 1));

  return (
    <div className="space-y-8 stagger pb-4">
      <header className="flex items-start justify-between gap-4">
        <div>
          <p className="font-display uppercase tracking-[0.18em] text-brand text-sm font-semibold">Your plan</p>
          <h1 className="font-display text-3xl md:text-4xl font-extrabold text-ink uppercase tracking-tight mt-1">Program</h1>
          <p className="text-muted text-sm mt-2">Pick a split, set your week, track every session.</p>
        </div>
        {streak > 0 && (
          <div className="flex items-center gap-2 bg-surface border border-line rounded-xl px-3 py-2 shadow-plate shrink-0">
            <Flame className="text-brand" size={18} />
            <div className="leading-none">
              <span className="font-mono text-xl font-semibold text-ink tabular-nums">{streak}</span>
              <span className="block text-[10px] uppercase tracking-wide text-faint font-semibold mt-0.5">day streak</span>
            </div>
          </div>
        )}
      </header>

      {/* Today's scheduled session */}
      {program && (
        <section>
          <h2 className="font-display text-xl font-bold uppercase tracking-wide text-ink mb-4">Today</h2>
          {todaysWorkout ? (
            <WorkoutDoneCard session={todaysWorkout} />
          ) : todayTemplate ? (
            <button
              onClick={() => handleStartTemplate(todayTemplate)}
              className="press w-full flex items-center justify-between bg-brand hover:bg-brand-strong text-on-brand p-5 rounded-2xl transition-colors shadow-plate group cursor-pointer text-left"
            >
              <div className="flex items-center gap-4 min-w-0">
                <div className="bg-on-brand/20 p-3 rounded-xl shrink-0">
                  <Play size={24} className="fill-current" />
                </div>
                <div className="min-w-0">
                  <p className="text-on-brand/80 text-xs uppercase tracking-wide font-semibold">{WEEKDAY_LABELS[todayWeekday]}</p>
                  <h3 className="font-display font-bold text-xl uppercase tracking-wide leading-none mt-0.5 truncate">{todayTemplate.name}</h3>
                  <p className="text-on-brand/80 text-sm mt-1">{todayTemplate.exercises.length} exercises · {isDeloadOn(program, new Date()) ? 'deload week' : 'tap to start'}</p>
                </div>
              </div>
            </button>
          ) : (
            <div className="flex items-center gap-4 bg-surface border border-line rounded-2xl p-5">
              <div className="bg-cool/15 text-cool p-3 rounded-xl">
                <Moon size={24} />
              </div>
              <div>
                <h3 className="font-display font-bold text-xl uppercase tracking-wide text-ink leading-none">Rest day</h3>
                <p className="text-muted text-sm mt-1">Recover up — your next session is just ahead.</p>
              </div>
            </div>
          )}
        </section>
      )}

      {/* Weekly schedule */}
      {program && (
        <section>
          <div className="flex items-center justify-between mb-4">
            <div>
              <h2 className="font-display text-xl font-bold uppercase tracking-wide text-ink">{program.name}</h2>
              <p className="text-xs text-muted mt-1">Tap a day to assign one of your routines.</p>
            </div>
            <button
              onClick={handleClear}
              className="press inline-flex items-center gap-1.5 text-sm text-muted hover:text-danger transition-colors cursor-pointer"
            >
              <Trash2 size={15} /> Remove
            </button>
          </div>

          {changes.length > 0 && (
            <div className="mb-3 rounded-xl border border-brand/40 bg-brand/5 px-4 py-3 text-sm text-ink">
              <p className="font-semibold text-brand">Changed on your iPhone</p>
              <ul className="mt-1 space-y-0.5">
                {changes.map(change => (
                  <li key={change.date.getTime()}>
                    {change.date.toLocaleDateString(undefined, { weekday: 'short', day: 'numeric', month: 'short' })}: {change.name}
                  </li>
                ))}
              </ul>
            </div>
          )}

          <div className="space-y-2">
            {WEEK_ORDER.map(weekday => {
              const day = program.days.find(entry => entry.weekday === weekday);
              const isToday = weekday === todayWeekday;
              return (
                <div
                  key={weekday}
                  className={`flex items-center gap-3 rounded-xl border px-3 py-2.5 transition-colors ${
                    isToday ? 'border-brand/60 bg-brand/5' : 'border-line bg-surface'
                  }`}
                >
                  <div className="w-12 shrink-0">
                    <span className={`font-display font-bold uppercase text-sm ${isToday ? 'text-brand' : 'text-ink'}`}>
                      {WEEKDAY_SHORT[weekday]}
                    </span>
                  </div>
                  <select
                    value={day?.templateId ?? ''}
                    onChange={event => assignProgramDay(weekday, event.target.value || null)}
                    className="flex-1 min-w-0 bg-canvas border border-line rounded-lg px-3 py-2 text-sm text-ink focus:outline-none focus:ring-1 focus:ring-brand cursor-pointer"
                  >
                    <option value="">Rest</option>
                    {templates.map(template => (
                      <option key={template.id} value={template.id}>{template.name}</option>
                    ))}
                  </select>
                </div>
              );
            })}
          </div>
        </section>
      )}

      {/* Starter programs */}
      <section>
        <div className="flex items-center gap-2 mb-1">
          <Sparkles size={18} className="text-brand" />
          <h2 className="font-display text-xl font-bold uppercase tracking-wide text-ink">
            {program ? 'Switch program' : 'Choose a program'}
          </h2>
        </div>
        <p className="text-xs text-muted mb-4">
          Proven splits, ready in a tap. We fill each day with matching exercises from your library.
        </p>

        <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
          {STARTER_PROGRAMS.map(starter => {
            const isCurrent = program?.name === starter.name;
            return (
              <div
                key={starter.id}
                className="lift bg-surface border border-line rounded-2xl p-5 shadow-plate flex flex-col"
              >
                <div className="flex items-start justify-between gap-3">
                  <div>
                    <h3 className="font-display text-lg font-bold text-ink uppercase tracking-wide">{starter.name}</h3>
                    <p className="text-xs text-faint mt-0.5">{starter.level} · {starter.daysPerWeek} days / week</p>
                  </div>
                  {isCurrent && (
                    <span className="inline-flex items-center gap-1 text-[10px] font-bold uppercase tracking-wide text-ok bg-ok/10 px-2 py-1 rounded-full shrink-0">
                      <Check size={12} /> Active
                    </span>
                  )}
                </div>
                <p className="text-sm text-muted mt-2">{starter.tagline}</p>
                <div className="flex flex-wrap gap-1.5 mt-3">
                  {starter.days.map(day => (
                    <span key={day.label} className="inline-flex items-center gap-1 text-xs text-muted bg-canvas border border-line rounded-lg px-2 py-1">
                      <Dumbbell size={12} className="text-brand" /> {day.label}
                    </span>
                  ))}
                </div>
                <button
                  onClick={() => handleApplyStarter(starter)}
                  disabled={isCurrent}
                  className="press mt-4 w-full inline-flex items-center justify-center gap-2 bg-brand text-on-brand font-display font-bold uppercase tracking-wide text-sm py-2.5 rounded-xl hover:bg-brand-strong transition-colors cursor-pointer disabled:opacity-50 disabled:cursor-not-allowed"
                >
                  {isCurrent ? 'Your current program' : 'Set as my program'}
                </button>
              </div>
            );
          })}
        </div>
      </section>

      {/* Month tracker */}
      <section>
        <div className="flex items-center justify-between mb-4">
          <div className="flex items-center gap-2">
            <CalendarDays size={18} className="text-brand" />
            <h2 className="font-display text-xl font-bold uppercase tracking-wide text-ink">Tracker</h2>
          </div>
          <div className="flex items-center gap-1">
            <button onClick={() => shiftMonth(-1)} className="press p-2 rounded-lg bg-surface border border-line text-ink hover:bg-surface-2 transition-colors cursor-pointer" aria-label="Previous month">
              <ChevronLeft size={16} />
            </button>
            <span className="font-display font-bold uppercase tracking-wide text-sm text-ink w-36 text-center">{monthLabel}</span>
            <button onClick={() => shiftMonth(1)} className="press p-2 rounded-lg bg-surface border border-line text-ink hover:bg-surface-2 transition-colors cursor-pointer" aria-label="Next month">
              <ChevronRight size={16} />
            </button>
          </div>
        </div>

        <div className="bg-surface border border-line rounded-2xl p-4 shadow-plate">
          <div className="grid grid-cols-7 gap-1 mb-2">
            {WEEK_ORDER.map(weekday => (
              <div key={weekday} className="text-center text-[10px] font-semibold uppercase tracking-wide text-faint">
                {WEEKDAY_SHORT[weekday]}
              </div>
            ))}
          </div>
          <div className="grid grid-cols-7 gap-1">
            {monthCells.map((cell, index) => {
              if (!cell) return <div key={`blank-${index}`} />;
              const key = dateKey(cell);
              const isCompleted = completedDates.has(key);
              const isToday = key === todayStr;
              const scheduled = templateOn(program, templates, cell);
              const isTraining = scheduled !== null;
              return (
                <div
                  key={key}
                  className={`aspect-square rounded-lg flex flex-col items-center justify-center text-sm transition-colors ${
                    isCompleted
                      ? 'bg-brand text-on-brand font-bold'
                      : isToday
                        ? 'bg-canvas ring-1 ring-brand text-ink'
                        : 'bg-canvas text-muted'
                  }`}
                  title={isCompleted ? 'Workout logged' : scheduled?.name}
                >
                  <span className="tabular-nums font-mono leading-none">{cell.getDate()}</span>
                  {!isCompleted && isTraining && (
                    <span className="mt-1 h-1 w-1 rounded-full bg-brand/70" />
                  )}
                </div>
              );
            })}
          </div>
          <div className="flex items-center gap-4 mt-4 text-[11px] text-muted">
            <span className="inline-flex items-center gap-1.5"><span className="h-3 w-3 rounded bg-brand" /> Logged</span>
            <span className="inline-flex items-center gap-1.5"><span className="h-1.5 w-1.5 rounded-full bg-brand/70" /> Training day</span>
            <span className="inline-flex items-center gap-1.5"><span className="h-3 w-3 rounded bg-canvas ring-1 ring-brand" /> Today</span>
          </div>
        </div>
      </section>

      {toast && (
        <div className="fixed left-1/2 -translate-x-1/2 bottom-[calc(6rem+env(safe-area-inset-bottom))] md:bottom-6 z-50 bg-ink text-canvas text-sm font-medium px-4 py-2.5 rounded-xl shadow-plate animate-pop-in">
          {toast}
        </div>
      )}
    </div>
  );
};

export default Plan;
