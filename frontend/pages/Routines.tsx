import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { Plus, Play, Pencil, Trash2, ClipboardList, Minus, X, Check, Dumbbell } from 'lucide-react';
import { useAppContext } from '../context/AppContext';
import { cleanTarget, formatRest, formatTarget } from '../utils/exercises';
import ExerciseBrowser from '../components/ExerciseBrowser';
import type { Exercise, TemplateExercise, WorkoutTemplate } from '../types';

const REST_OPTIONS = [45, 60, 75, 90, 120, 150, 180, 240];

const Routines: React.FC = () => {
  const { templates, activeWorkout, startWorkoutFromTemplate, deleteTemplate, createTemplate, updateTemplate } = useAppContext();
  const navigate = useNavigate();
  const [creating, setCreating] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [name, setName] = useState('');
  const [picked, setPicked] = useState<TemplateExercise[]>([]);

  const resetCreate = () => {
    setCreating(false);
    setEditingId(null);
    setName('');
    setPicked([]);
  };

  const togglePick = (exercise: Exercise) => {
    setPicked(prev => {
      if (prev.some(item => item.exerciseId === exercise.id)) {
        return prev.filter(item => item.exerciseId !== exercise.id);
      }
      return [...prev, { exerciseId: exercise.id, name: exercise.name, muscleGroup: exercise.muscleGroup, targetSets: 3 }];
    });
  };

  const adjustSets = (exerciseId: string, delta: number) => {
    setPicked(prev => prev.map(item =>
      item.exerciseId === exerciseId
        ? { ...item, targetSets: Math.min(10, Math.max(1, item.targetSets + delta)) }
        : item,
    ));
  };

  const updatePicked = (exerciseId: string, changes: Partial<TemplateExercise>) => {
    setPicked(prev => prev.map(item => (item.exerciseId === exerciseId ? { ...item, ...changes } : item)));
  };

  const handleSave = () => {
    if (!name.trim() || picked.length === 0) return;
    // Drop empty target fields so no undefined value is synced.
    const exercises = picked.map(({ reps, restSeconds, note, ...rest }) => ({
      ...rest,
      ...cleanTarget({ reps, restSeconds, note }),
    }));
    if (editingId) {
      updateTemplate(editingId, name, exercises);
    } else {
      createTemplate(name, exercises);
    }
    resetCreate();
  };

  const handleEdit = (template: WorkoutTemplate) => {
    setEditingId(template.id);
    setName(template.name);
    setPicked(template.exercises.map(exercise => ({ ...exercise })));
    setCreating(true);
  };

  const handleStart = (template: WorkoutTemplate) => {
    if (activeWorkout && !window.confirm('You have an active workout. Discard it and start this routine?')) {
      return;
    }
    startWorkoutFromTemplate(template);
    navigate('/workout');
  };

  const handleDelete = (template: WorkoutTemplate) => {
    if (window.confirm(`Delete "${template.name}"? This can't be undone.`)) {
      deleteTemplate(template.id);
    }
  };

  if (creating) {
    return (
      <div className="flex flex-col space-y-5">
        <header className="flex items-center justify-between">
          <div>
            <h1 className="font-display text-3xl font-extrabold text-ink uppercase tracking-tight">{editingId ? 'Edit Routine' : 'New Routine'}</h1>
            <p className="text-muted text-sm mt-1">Name it, pick your lifts, set your targets.</p>
          </div>
          <button onClick={resetCreate} className="press p-2 text-muted hover:text-ink transition-colors cursor-pointer" aria-label="Cancel">
            <X size={22} />
          </button>
        </header>

        <input
          type="text"
          value={name}
          onChange={event => setName(event.target.value)}
          placeholder="Routine name — e.g. Push Day A"
          className="w-full bg-surface border border-line rounded-xl px-4 py-3 text-ink focus:outline-none focus:ring-1 focus:ring-brand"
        />

        {picked.length > 0 && (
          <div className="space-y-2">
            <p className="text-xs font-semibold uppercase tracking-widest text-muted">{picked.length} selected</p>
            {picked.map(item => (
              <div key={item.exerciseId} className="bg-surface border border-line rounded-xl px-4 py-2.5 space-y-2">
              <div className="flex items-center justify-between">
                <span className="font-medium text-ink truncate pr-3">{item.name}</span>
                <div className="flex items-center gap-2 shrink-0">
                  <button onClick={() => adjustSets(item.exerciseId, -1)} className="press h-7 w-7 rounded-lg bg-canvas border border-line text-ink flex items-center justify-center cursor-pointer" aria-label="Fewer sets">
                    <Minus size={14} />
                  </button>
                  <span className="font-mono text-sm w-16 text-center text-muted">{item.targetSets} sets</span>
                  <button onClick={() => adjustSets(item.exerciseId, 1)} className="press h-7 w-7 rounded-lg bg-canvas border border-line text-ink flex items-center justify-center cursor-pointer" aria-label="More sets">
                    <Plus size={14} />
                  </button>
                </div>
              </div>
              <div className="grid grid-cols-[5rem_6rem_1fr] gap-2">
                <input
                  type="text"
                  value={item.reps ?? ''}
                  onChange={event => updatePicked(item.exerciseId, { reps: event.target.value })}
                  placeholder="Reps"
                  aria-label={`Reps for ${item.name}`}
                  className="min-w-0 bg-canvas border border-line rounded-lg px-2 py-1.5 text-sm text-ink focus:outline-none focus:ring-1 focus:ring-brand"
                />
                <select
                  value={item.restSeconds ?? ''}
                  onChange={event => updatePicked(item.exerciseId, { restSeconds: event.target.value ? Number(event.target.value) : undefined })}
                  aria-label={`Rest for ${item.name}`}
                  className="min-w-0 bg-canvas border border-line rounded-lg px-2 py-1.5 text-sm text-ink focus:outline-none focus:ring-1 focus:ring-brand cursor-pointer"
                >
                  <option value="">Rest</option>
                  {REST_OPTIONS.map(seconds => <option key={seconds} value={seconds}>{formatRest(seconds)}</option>)}
                </select>
                <input
                  type="text"
                  value={item.note ?? ''}
                  onChange={event => updatePicked(item.exerciseId, { note: event.target.value })}
                  placeholder="Note, e.g. start 40 kg"
                  aria-label={`Note for ${item.name}`}
                  className="min-w-0 bg-canvas border border-line rounded-lg px-2 py-1.5 text-sm text-ink focus:outline-none focus:ring-1 focus:ring-brand"
                />
              </div>
              </div>
            ))}
          </div>
        )}

        <div>
          <ExerciseBrowser onSelect={togglePick} selectedIds={picked.map(item => item.exerciseId)} />
        </div>

        <button
          onClick={handleSave}
          disabled={!name.trim() || picked.length === 0}
          className="press sticky bottom-[calc(5rem+env(safe-area-inset-bottom))] md:bottom-4 z-20 shadow-plate w-full inline-flex items-center justify-center gap-2 bg-brand text-on-brand font-display font-bold uppercase tracking-wide py-3.5 rounded-xl hover:bg-brand-strong transition-colors cursor-pointer disabled:opacity-50 disabled:cursor-not-allowed"
        >
          <Check size={18} /> Save routine
        </button>
      </div>
    );
  }

  return (
    <div className="flex flex-col space-y-6 stagger">
      <header className="flex items-start justify-between gap-4">
        <div>
          <h1 className="font-display text-3xl font-extrabold text-ink uppercase tracking-tight mb-2">Routines</h1>
          <p className="text-muted text-sm">Your saved workouts, ready to run.</p>
        </div>
        <button
          onClick={() => setCreating(true)}
          className="press inline-flex items-center gap-2 bg-brand text-on-brand font-display font-bold uppercase tracking-wide text-sm px-4 py-2.5 rounded-xl hover:bg-brand-strong transition-colors cursor-pointer shrink-0"
        >
          <Plus size={18} /> New
        </button>
      </header>

      <div className="pb-4 space-y-3">
        {templates.length === 0 ? (
          <div className="text-center py-16 text-muted">
            <ClipboardList className="mx-auto mb-4 opacity-50" size={48} />
            <p className="font-medium text-ink">No routines yet</p>
            <p className="text-sm mt-1 mb-6">Save a go-to workout once and start it in a tap.</p>
            <button
              onClick={() => setCreating(true)}
              className="press inline-flex items-center gap-2 bg-surface border border-line text-ink font-display font-bold uppercase tracking-wide text-sm px-5 py-2.5 rounded-xl hover:bg-surface-2 transition-colors cursor-pointer"
            >
              <Plus size={18} /> Create your first routine
            </button>
          </div>
        ) : (
          templates.map(template => (
            <div key={template.id} className="lift bg-surface border border-line rounded-2xl p-5 shadow-plate">
              <div className="flex items-start justify-between gap-3">
                <div className="min-w-0">
                  <h3 className="font-display text-lg font-bold text-ink uppercase tracking-wide truncate">{template.name}</h3>
                  <div className="flex items-center gap-1.5 text-sm text-muted mt-1">
                    <Dumbbell size={14} />
                    {template.exercises.length} exercise{template.exercises.length === 1 ? '' : 's'}
                  </div>
                  {template.exercises.some(exercise => formatTarget(exercise.targetSets, exercise)) ? (
                    <ul className="text-xs text-faint mt-2 space-y-0.5">
                      {template.exercises.map(exercise => {
                        const target = formatTarget(exercise.targetSets, exercise);
                        return (
                          <li key={exercise.exerciseId} className="truncate">
                            <span className="text-muted">{exercise.name}</span>{target && ` · ${target}`}
                          </li>
                        );
                      })}
                    </ul>
                  ) : (
                    <p className="text-xs text-faint mt-2 truncate">
                      {template.exercises.map(exercise => exercise.name).join(' · ') || 'Empty routine'}
                    </p>
                  )}
                </div>
                <div className="flex gap-2 shrink-0">
                  <button onClick={() => handleEdit(template)} className="press p-2 bg-canvas text-ink rounded-lg hover:bg-surface-2 transition-colors border border-line cursor-pointer" title="Edit">
                    <Pencil size={16} />
                  </button>
                  <button onClick={() => handleDelete(template)} className="press p-2 bg-canvas text-danger rounded-lg hover:bg-surface-2 transition-colors border border-line cursor-pointer" title="Delete">
                    <Trash2 size={16} />
                  </button>
                </div>
              </div>
              <button
                onClick={() => handleStart(template)}
                className="press w-full inline-flex items-center justify-center gap-2 bg-brand text-on-brand font-display font-bold uppercase tracking-wide text-sm py-2.5 rounded-xl hover:bg-brand-strong transition-colors cursor-pointer mt-4"
              >
                <Play size={16} /> Start routine
              </button>
            </div>
          ))
        )}
      </div>
    </div>
  );
};

export default Routines;
