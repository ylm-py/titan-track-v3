import React from 'react';
import { ArrowDownCircle, ArrowUpCircle } from 'lucide-react';
import type { WeightSuggestion } from '../utils/progression';
import { formatNumber } from '../utils/format';

interface SuggestionStripProps {
  suggestion: WeightSuggestion;
  isMachine: boolean; // fixed plates, so the exact number may not exist on it
  onUse: () => void;
}

// "Try 57.5 kg" with the reason, and a button that fills it in.
const SuggestionStrip: React.FC<SuggestionStripProps> = ({ suggestion, isMachine, onUse }) => {
  const weight = `${formatNumber(suggestion.weight, 2)} kg`;
  const isIncrease = suggestion.kind === 'increase';
  const Icon = isIncrease ? ArrowUpCircle : ArrowDownCircle;
  return (
    <div className="flex items-center gap-3 px-4 py-2.5 border-b border-line bg-ok/10">
      <Icon size={20} className="text-ok shrink-0" />
      <div className="flex-1 min-w-0">
        <p className="text-sm font-semibold text-ink">{isIncrease ? `Try ${weight}` : `Go lighter: ${weight}`}</p>
        <p className="text-xs text-muted">
          {isIncrease
            ? `You reached ${suggestion.reps.upper} reps last time.${isMachine ? ' Or the next plate up.' : ''}`
            : 'No extra rep in 3 workouts. Build back up from here.'}
        </p>
      </div>
      <button
        type="button"
        onClick={onUse}
        aria-label={`Use ${weight}`}
        className="shrink-0 px-4 py-2 rounded-lg border border-ok/40 text-ok text-sm font-semibold hover:bg-ok/10 transition-colors cursor-pointer"
      >
        Use
      </button>
    </div>
  );
};

export default SuggestionStrip;
