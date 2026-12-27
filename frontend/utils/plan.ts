import type { Program, WorkoutTemplate } from '../types';
import { localDateKey } from './exercises.ts';

// The plan on real dates: the weekly routine, unless that day was changed. The iPhone app
// has the same rules in Program+Days.swift.

const DELOAD_DAYS = 7;

// `undefined` when the day follows the weekly plan, `null` when it was made a rest day.
const changedTemplateId = (program: Program, date: Date): string | null | undefined => {
  const change = program.changes?.find(entry => entry.date === localDateKey(date));
  return change && (change.templateId ?? null);
};

export const templateIdOn = (program: Program | null, date: Date): string | null => {
  if (!program) return null;
  const changed = changedTemplateId(program, date);
  if (changed !== undefined) return changed;
  return program.days.find(day => day.weekday === date.getDay())?.templateId ?? null;
};

export const templateOn = (program: Program | null, templates: WorkoutTemplate[], date: Date): WorkoutTemplate | null => {
  const id = templateIdOn(program, date);
  return templates.find(template => template.id === id) ?? null;
};

// The days from today that differ from the weekly plan.
export const upcomingChanges = (program: Program, templates: WorkoutTemplate[], now: Date = new Date()) => {
  const today = localDateKey(now);
  return (program.changes ?? [])
    .filter(change => change.date >= today)
    .map(change => {
      const [year, month, day] = change.date.split('-').map(Number);
      return {
        date: new Date(year, month - 1, day),
        name: templates.find(template => template.id === change.templateId)?.name ?? 'Rest',
      };
    });
};

export const isDeloadOn = (program: Program | null, date: Date): boolean => {
  if (!program?.deloadStart) return false;
  const [year, month, day] = program.deloadStart.split('-').map(Number);
  const key = localDateKey(date);
  return key >= program.deloadStart && key <= localDateKey(new Date(year, month - 1, day + DELOAD_DAYS - 1));
};

// Forgets a deleted routine: its weekdays become rest days.
export const removeTemplateFromProgram = (program: Program, templateId: string): Program => {
  const { changes, ...rest } = program;
  const kept = (changes ?? []).filter(change => change.templateId !== templateId);
  return {
    ...rest,
    days: program.days.map(day => (day.templateId === templateId ? { ...day, templateId: null, label: 'Rest' } : day)),
    ...(kept.length > 0 ? { changes: kept } : {}),
  };
};
