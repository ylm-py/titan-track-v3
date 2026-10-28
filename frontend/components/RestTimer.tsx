import React from 'react';
import { Minus, Plus, SkipForward, Timer } from 'lucide-react';

interface RestTimerProps {
  remaining: number; // seconds left
  total: number; // seconds the rest started at
  onAdjust: (deltaSeconds: number) => void;
  onSkip: () => void;
}

const formatClock = (seconds: number): string => {
  const m = Math.floor(seconds / 60);
  const s = seconds % 60;
  return `${m}:${s.toString().padStart(2, '0')}`;
};

const RestTimer: React.FC<RestTimerProps> = ({ remaining, total, onAdjust, onSkip }) => {
  const progress = total > 0 ? Math.max(0, Math.min(1, remaining / total)) : 0;

  return (
    <div className="fixed inset-x-0 bottom-[calc(5rem+env(safe-area-inset-bottom))] md:bottom-6 z-40 flex justify-center px-4 pointer-events-none">
      <div className="pointer-events-auto w-full max-w-md bg-surface border border-brand/40 rounded-2xl shadow-plate overflow-hidden">
        <div className="h-1 bg-brand/15">
          <div
            className="h-full bg-brand transition-[width] duration-200 ease-linear"
            style={{ width: `${progress * 100}%` }}
          />
        </div>
        <div className="flex items-center justify-between gap-3 p-3">
          <div className="flex items-center gap-2 text-brand">
            <Timer size={18} />
            <span className="font-mono text-2xl font-bold tabular-nums text-ink">{formatClock(remaining)}</span>
            <span className="text-xs text-muted uppercase tracking-wide">rest</span>
          </div>
          <div className="flex items-center gap-1.5">
            <button
              onClick={() => onAdjust(-15)}
              aria-label="Subtract 15 seconds"
              className="flex items-center gap-0.5 px-2 py-1.5 rounded-lg bg-canvas border border-line text-muted hover:text-ink text-xs font-semibold cursor-pointer transition-colors"
            >
              <Minus size={12} /> 15s
            </button>
            <button
              onClick={() => onAdjust(15)}
              aria-label="Add 15 seconds"
              className="flex items-center gap-0.5 px-2 py-1.5 rounded-lg bg-canvas border border-line text-muted hover:text-ink text-xs font-semibold cursor-pointer transition-colors"
            >
              <Plus size={12} /> 15s
            </button>
            <button
              onClick={onSkip}
              aria-label="Skip rest"
              className="flex items-center gap-1 px-3 py-1.5 rounded-lg bg-brand text-on-brand hover:bg-brand-strong text-xs font-bold cursor-pointer transition-colors"
            >
              <SkipForward size={14} /> Skip
            </button>
          </div>
        </div>
      </div>
    </div>
  );
};

export default RestTimer;
