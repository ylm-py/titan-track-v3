import React, { useState } from 'react';
import { BARS, explainBarWeight, weightConvention } from '../utils/weightConvention';
import { formatNumber } from '../utils/format';

interface WeightNoteProps {
  exerciseId: string;
  name: string;
  equipment?: string;
  weight: number;
}

const storageKey = (exerciseId: string): string => `titantrack-bar-${exerciseId}`;

const readBar = (exerciseId: string, fallback: number): number => {
  try {
    const stored = localStorage.getItem(storageKey(exerciseId));
    const bar = Number(stored);
    return stored !== null && BARS.includes(bar) ? bar : fallback;
  } catch {
    return fallback;
  }
};

// Says what the logged number includes: bar and plates together, or one dumbbell. The bar is
// remembered for each exercise in this browser, since a curl bar is not a bench bar.
const WeightNote: React.FC<WeightNoteProps> = ({ exerciseId, name, equipment, weight }) => {
  const convention = weightConvention(equipment, name);
  const [chosenBar, setChosenBar] = useState<number | null>(null);

  if (convention.kind === 'plain') return null;
  if (convention.kind === 'dumbbell') {
    return <p className="text-xs text-muted mb-3 px-2">Log the weight of one dumbbell</p>;
  }

  const bar = chosenBar ?? readBar(exerciseId, convention.defaultBar);
  const chooseBar = (next: number) => {
    setChosenBar(next);
    try {
      localStorage.setItem(storageKey(exerciseId), String(next));
    } catch {
      /* storage blocked: the choice lasts until the page closes */
    }
  };

  return (
    <div className="flex flex-wrap items-center justify-between gap-2 text-xs text-muted mb-3 px-2">
      <span>{explainBarWeight(weight, bar)}</span>
      <select
        aria-label={`Bar for ${name}`}
        value={bar}
        onChange={event => chooseBar(Number(event.target.value))}
        className="bg-canvas border border-line rounded-md px-2 py-1 text-ink cursor-pointer"
      >
        {BARS.map(option => (
          <option key={option} value={option}>{option === 0 ? 'Fixed bar, no plates' : `${formatNumber(option, 2)} kg bar`}</option>
        ))}
      </select>
    </div>
  );
};

export default WeightNote;
