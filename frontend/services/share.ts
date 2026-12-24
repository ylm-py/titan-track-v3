import type { WorkoutSession, LoggedExercise, Exercise } from '../types';
import { isWorkingSet } from '../utils/exercises';
import { formatNumber } from '../utils/format';

export type ShareResult = 'shared' | 'copied' | 'cancelled' | 'unsupported';

const resolveName = (loggedExercise: LoggedExercise, exercises: Exercise[]): string => {
  if (loggedExercise.name) return loggedExercise.name;
  const match = exercises.find(exercise => exercise.id === loggedExercise.exerciseId);
  return match?.name ?? 'Exercise';
};

export interface WorkoutSummary {
  title: string;
  dateLabel: string;
  durationMinutes: number;
  totalSets: number;
  totalVolume: number;
  exerciseCount: number;
  lines: string[];
}

export const buildSummary = (session: WorkoutSession, exercises: Exercise[]): WorkoutSummary => {
  let totalSets = 0;
  let totalVolume = 0;
  const lines: string[] = [];

  for (const loggedExercise of session.exercises) {
    const completed = loggedExercise.sets.filter(isWorkingSet);
    if (completed.length === 0) continue;
    totalSets += completed.length;
    for (const set of completed) {
      totalVolume += set.reps * set.weight;
    }
    const topSet = completed.reduce((best, set) =>
      set.weight > best.weight ? set : best, completed[0]);
    lines.push(`${resolveName(loggedExercise, exercises)} — ${completed.length}×, top ${formatNumber(topSet.weight, 2)}kg × ${topSet.reps}`);
  }

  return {
    title: session.name,
    dateLabel: new Date(session.date).toLocaleDateString(undefined, { weekday: 'long', month: 'short', day: 'numeric' }),
    durationMinutes: session.durationMinutes,
    totalSets,
    totalVolume: Math.round(totalVolume),
    exerciseCount: lines.length,
    lines,
  };
};

export const buildSummaryText = (session: WorkoutSession, exercises: Exercise[]): string => {
  const summary = buildSummary(session, exercises);
  const body = [
    `${summary.title} — ${summary.dateLabel}`,
    '',
    `⏱ ${summary.durationMinutes} min   •   ${summary.totalSets} sets   •   ${summary.totalVolume.toLocaleString()} kg lifted`,
    '',
    ...summary.lines.map(line => `• ${line}`),
    '',
    'Tracked with TitanTrack 💪',
  ];
  return body.join('\n');
};

const roundedRect = (ctx: CanvasRenderingContext2D, x: number, y: number, w: number, h: number, r: number): void => {
  ctx.beginPath();
  ctx.moveTo(x + r, y);
  ctx.arcTo(x + w, y, x + w, y + h, r);
  ctx.arcTo(x + w, y + h, x, y + h, r);
  ctx.arcTo(x, y + h, x, y, r);
  ctx.arcTo(x, y, x + w, y, r);
  ctx.closePath();
};

export const drawSummaryCard = async (session: WorkoutSession, exercises: Exercise[]): Promise<Blob | null> => {
  if (typeof document === 'undefined') return null;
  const summary = buildSummary(session, exercises);

  const size = 1080;
  const canvas = document.createElement('canvas');
  canvas.width = size;
  canvas.height = size;
  const ctx = canvas.getContext('2d');
  if (!ctx) return null;

  // Background
  const bg = ctx.createLinearGradient(0, 0, size, size);
  bg.addColorStop(0, '#121520');
  bg.addColorStop(1, '#1b2030');
  ctx.fillStyle = bg;
  ctx.fillRect(0, 0, size, size);

  // Ember accent bar
  ctx.fillStyle = '#e24a1c';
  ctx.fillRect(0, 0, size, 14);

  // Wordmark
  ctx.fillStyle = '#e24a1c';
  ctx.font = '700 40px "Barlow Condensed", Arial, sans-serif';
  ctx.textBaseline = 'top';
  ctx.fillText('TITANTRACK', 80, 90);

  // Title
  ctx.fillStyle = '#f4f6fb';
  ctx.font = '800 92px "Barlow Condensed", Arial, sans-serif';
  const title = summary.title.length > 22 ? `${summary.title.slice(0, 21)}…` : summary.title;
  ctx.fillText(title.toUpperCase(), 80, 150);

  ctx.fillStyle = '#9aa4b8';
  ctx.font = '500 36px "Barlow", Arial, sans-serif';
  ctx.fillText(summary.dateLabel, 80, 268);

  // Stat tiles
  const stats = [
    { label: 'MINUTES', value: String(summary.durationMinutes) },
    { label: 'SETS', value: String(summary.totalSets) },
    { label: 'KG LIFTED', value: summary.totalVolume.toLocaleString() },
  ];
  const tileW = (size - 160 - 48) / 3;
  stats.forEach((stat, index) => {
    const x = 80 + index * (tileW + 24);
    ctx.fillStyle = 'rgba(255,255,255,0.05)';
    roundedRect(ctx, x, 360, tileW, 200, 24);
    ctx.fill();
    ctx.fillStyle = '#e24a1c';
    ctx.font = '800 72px "Barlow Condensed", Arial, sans-serif';
    ctx.textAlign = 'center';
    ctx.fillText(stat.value, x + tileW / 2, 400);
    ctx.fillStyle = '#9aa4b8';
    ctx.font = '600 28px "Barlow", Arial, sans-serif';
    ctx.fillText(stat.label, x + tileW / 2, 500);
    ctx.textAlign = 'left';
  });

  // Exercise lines
  ctx.fillStyle = '#c7cedb';
  ctx.font = '500 40px "Barlow", Arial, sans-serif';
  const visible = summary.lines.slice(0, 7);
  visible.forEach((line, index) => {
    const trimmed = line.length > 46 ? `${line.slice(0, 45)}…` : line;
    ctx.fillStyle = '#e24a1c';
    ctx.fillText('›', 80, 620 + index * 58);
    ctx.fillStyle = '#c7cedb';
    ctx.fillText(trimmed, 120, 620 + index * 58);
  });

  ctx.fillStyle = '#6b7384';
  ctx.font = '500 30px "Barlow", Arial, sans-serif';
  ctx.fillText('Build yours — one honest set at a time.', 80, size - 70);

  return new Promise(resolve => {
    canvas.toBlob(blob => resolve(blob), 'image/png', 0.92);
  });
};

export const shareWorkout = async (session: WorkoutSession, exercises: Exercise[]): Promise<ShareResult> => {
  const text = buildSummaryText(session, exercises);
  const nav = navigator as Navigator & {
    canShare?: (data: ShareData) => boolean;
    share?: (data: ShareData) => Promise<void>;
  };

  try {
    const blob = await drawSummaryCard(session, exercises);
    if (blob && nav.canShare && nav.share) {
      const file = new File([blob], 'titantrack-workout.png', { type: 'image/png' });
      if (nav.canShare({ files: [file] })) {
        await nav.share({ files: [file], title: session.name, text });
        return 'shared';
      }
    }
  } catch (err) {
    if ((err as Error).name === 'AbortError') return 'cancelled';
  }

  if (nav.share) {
    try {
      await nav.share({ title: session.name, text });
      return 'shared';
    } catch (err) {
      if ((err as Error).name === 'AbortError') return 'cancelled';
    }
  }

  try {
    await navigator.clipboard.writeText(text);
    return 'copied';
  } catch {
    return 'unsupported';
  }
};
