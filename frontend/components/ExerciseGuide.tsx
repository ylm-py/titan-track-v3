import React, { useState } from 'react';
import { ChevronDown, Info, PlayCircle } from 'lucide-react';
import { useExercisePhotos, youtubeSearchUrl } from '../utils/exercisePhotos';

interface ExerciseGuideProps {
  exerciseId: string;
  name: string;
  steps?: string[];
}

// Collapsible "how to" for the workout logger: start/end photos when we have them,
// the catalog's steps, and a YouTube search for every exercise.
const ExerciseGuide: React.FC<ExerciseGuideProps> = ({ exerciseId, name, steps = [] }) => {
  const photos = useExercisePhotos(exerciseId);
  const [open, setOpen] = useState(false);

  return (
    <div className="border-b border-line">
      <button
        type="button"
        onClick={() => setOpen(previous => !previous)}
        aria-expanded={open}
        className="w-full flex items-center gap-3 px-4 py-2 text-sm text-muted hover:text-ink transition-colors cursor-pointer"
      >
        {photos ? (
          <img src={photos[0]} alt="" loading="lazy" className="h-10 w-10 rounded-md object-cover border border-line bg-canvas shrink-0" />
        ) : (
          <Info size={18} className="text-brand shrink-0" />
        )}
        <span className="flex-1 text-left">{open ? 'Hide how to' : 'How to do it'}</span>
        <ChevronDown size={16} className={`transition-transform ${open ? 'rotate-180' : ''}`} />
      </button>

      {open && (
        <div className="px-4 pb-4 space-y-3">
          {photos && (
            <div className="grid grid-cols-2 gap-2">
              {photos.map((url, index) => (
                <figure key={url} className="m-0">
                  <img
                    src={url}
                    alt={`${name}: ${index === 0 ? 'start' : 'end'} position`}
                    loading="lazy"
                    className="w-full aspect-[4/3] object-cover rounded-lg border border-line bg-canvas"
                  />
                  <figcaption className="text-xs text-faint mt-1 text-center">{index === 0 ? 'Start' : 'End'}</figcaption>
                </figure>
              ))}
            </div>
          )}
          {steps.length > 0 && (
            <ol className="list-decimal pl-5 space-y-1.5 text-sm text-muted">
              {steps.map((step, index) => <li key={index}>{step}</li>)}
            </ol>
          )}
          <a
            href={youtubeSearchUrl(name)}
            target="_blank"
            rel="noopener noreferrer"
            className="inline-flex items-center gap-1.5 text-sm text-brand hover:underline"
          >
            <PlayCircle size={16} /> Watch on YouTube
          </a>
        </div>
      )}
    </div>
  );
};

export default ExerciseGuide;
