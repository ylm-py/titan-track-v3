import { useState } from 'react';

// The equipment your gym doesn't have, remembered in this browser. Storing what is missing
// means that new kinds of equipment show up by default.
const STORAGE_KEY = 'titantrack-hidden-equipment';

const read = (): string[] => {
  try {
    const stored: unknown = JSON.parse(localStorage.getItem(STORAGE_KEY) ?? '[]');
    return Array.isArray(stored) ? stored.filter((value): value is string => typeof value === 'string') : [];
  } catch {
    return [];
  }
};

export const useHiddenEquipment = (): [string[], (hidden: string[]) => void] => {
  const [hidden, setHidden] = useState(read);
  const update = (next: string[]) => {
    setHidden(next);
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(next));
    } catch {
      /* storage blocked: the choice lasts until the page closes */
    }
  };
  return [hidden, update];
};
