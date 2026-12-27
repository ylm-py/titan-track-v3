import type { BodyweightEntry, WeightPace } from '../types';

// The bodyweight change per week over the last four weeks: a straight line through the
// weigh-ins. The iPhone app has the same rules in WeightTrend.swift.

const DAY = 86_400_000;

// Null without three weigh-ins over at least a week, else the number is mostly noise.
export const weeklyRate = (log: BodyweightEntry[], now: Date = new Date()): number | null => {
  const points = log
    .map(entry => ({ time: new Date(entry.date).getTime(), weight: entry.weight }))
    .filter(point => point.time > now.getTime() - 28 * DAY && point.time <= now.getTime())
    .sort((first, second) => first.time - second.time);
  if (points.length < 3 || points[points.length - 1].time - points[0].time < 6.5 * DAY) return null;
  const xs = points.map(point => (point.time - points[0].time) / DAY);
  const meanX = xs.reduce((total, x) => total + x, 0) / xs.length;
  const meanY = points.reduce((total, point) => total + point.weight, 0) / points.length;
  const spread = xs.reduce((total, x) => total + (x - meanX) ** 2, 0);
  const slope = points.reduce((total, point, index) => total + (xs[index] - meanX) * (point.weight - meanY), 0) / spread;
  return Math.round(slope * 700) / 100;
};

export const paceStatus = (rate: number, pace: WeightPace): 'On track' | 'Too slow' | 'Too fast' | 'Going up' | 'Going down' => {
  if (rate >= pace.min && rate <= pace.max) return 'On track';
  const isOver = rate > pace.max;
  if (pace.min < 0 && pace.max > 0) return isOver ? 'Going up' : 'Going down';
  return isOver === pace.max > 0 ? 'Too fast' : 'Too slow';
};
