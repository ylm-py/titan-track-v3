import React, { useState } from 'react';
import { ChevronLeft, ChevronRight, Dumbbell, Plus, RefreshCw, Search } from 'lucide-react';
import type { Exercise } from '../types';
import { useExerciseCatalog } from '../context/ExerciseCatalogContext';
import { filterExercises } from '../utils/exercises';
import { useExercisePhotos, youtubeSearchUrl } from '../utils/exercisePhotos';

interface ExerciseBrowserProps {
  onSelect: (exercise: Exercise) => void;
  selectedIds: string[];
}

const PAGE_SIZE = 24;

const ExercisePhoto: React.FC<{ exercise: Exercise }> = ({ exercise }) => {
  const photos = useExercisePhotos(exercise.id);
  if (photos) {
    return <img src={photos[0]} alt={exercise.name} width={180} height={135} loading="lazy" className="w-[180px] h-[135px] max-w-full object-cover rounded-md border border-line bg-canvas" />;
  }
  if (!exercise.imageUrl) return null;
  return (
    <figure>
      <img src={exercise.imageUrl} alt={exercise.name} width={180} height={180} loading="lazy" className="w-[180px] h-[180px] max-w-full object-contain" />
      <figcaption className="text-xs text-muted mt-1">{exercise.attribution}</figcaption>
    </figure>
  );
};

const ExerciseBrowser: React.FC<ExerciseBrowserProps> = ({ onSelect, selectedIds }) => {
  const { exercises, isLoading, errorMessage, refreshCatalog } = useExerciseCatalog();
  const [search, setSearch] = useState('');
  const [category, setCategory] = useState('');
  const [equipment, setEquipment] = useState('');
  const [pageIndex, setPageIndex] = useState(0);
  const categories = [...new Set(exercises.map(exercise => exercise.category ?? exercise.muscleGroup))].sort((first, second) => first.localeCompare(second));
  const equipmentOptions = [...new Set(exercises.map(exercise => exercise.equipment).filter((value): value is string => Boolean(value)))].sort((first, second) => first.localeCompare(second));
  const matches = filterExercises(exercises, search, category, equipment);
  const pageCount = Math.max(1, Math.ceil(matches.length / PAGE_SIZE));
  const currentPage = Math.min(pageIndex, pageCount - 1);
  const visibleExercises = matches.slice(currentPage * PAGE_SIZE, (currentPage + 1) * PAGE_SIZE);

  return (
    <div className="space-y-4 pb-6">
      <div className="flex gap-2 items-center">
        <div className="relative flex-1 min-w-0">
          <Search className="absolute left-3 top-1/2 -translate-y-1/2 text-muted" size={20} />
          <input
            type="search"
            aria-label="Search exercises"
            placeholder="Search exercises, equipment, muscles..."
            value={search}
            onChange={event => { setSearch(event.target.value); setPageIndex(0); }}
            className="w-full bg-surface border border-line rounded-lg pl-10 pr-3 py-3 text-ink focus:outline-none focus:ring-1 focus:ring-brand"
          />
        </div>
        <button type="button" aria-label="Refresh exercises" title="Refresh exercises" onClick={refreshCatalog} disabled={isLoading} className="p-3 border border-line rounded-lg text-muted disabled:opacity-50 hover:text-brand transition-colors cursor-pointer">
          <RefreshCw size={20} className={isLoading ? 'animate-spin' : ''} />
        </button>
      </div>

      <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
        <label className="text-sm text-muted">
          <span>Body part</span>
          <select value={category} onChange={event => { setCategory(event.target.value); setPageIndex(0); }} className="block w-full bg-surface border border-line rounded-lg p-2 mt-1 text-ink">
            <option value="">All body parts</option>
            {categories.map(option => <option key={option} value={option}>{option}</option>)}
          </select>
        </label>
        <label className="text-sm text-muted">
          <span>Equipment</span>
          <select value={equipment} onChange={event => { setEquipment(event.target.value); setPageIndex(0); }} className="block w-full bg-surface border border-line rounded-lg p-2 mt-1 text-ink">
            <option value="">All equipment</option>
            {equipmentOptions.map(option => <option key={option} value={option}>{option}</option>)}
          </select>
        </label>
      </div>

      {isLoading && <output className="block text-muted">Loading exercises...</output>}
      {errorMessage && <p className="text-danger" role="alert">{errorMessage}</p>}
      {!isLoading && !errorMessage && exercises.length === 0 && <p className="text-muted">No exercises available yet.</p>}
      {!isLoading && !errorMessage && exercises.length > 0 && matches.length === 0 && <p className="text-muted">No matching exercises. Try another search or clear the filters.</p>}
      {!isLoading && !errorMessage && matches.length > 0 && (
        <>
          <p className="text-sm text-muted">{matches.length} exercises</p>
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            {visibleExercises.map(exercise => {
              const isAdded = selectedIds.includes(exercise.id);
              return (
                <article key={exercise.id} className="border border-line rounded-lg p-4 min-w-0 bg-surface flex flex-col gap-3 shadow-plate">
                  <div className="flex items-start gap-3">
                    <Dumbbell className="text-brand shrink-0 mt-1" size={22} />
                    <div className="min-w-0">
                      <h2 className="text-base font-semibold text-ink break-words">{exercise.name}</h2>
                      <p className="text-xs text-muted mt-1">{exercise.category} / {exercise.equipment}</p>
                      <p className="text-xs text-muted mt-1">Target: {exercise.target}</p>
                    </div>
                  </div>
                  <ExercisePhoto exercise={exercise} />
                  <details className="text-sm text-muted">
                    <summary className="cursor-pointer text-brand">Instructions</summary>
                    {exercise.steps?.length ? (
                      <ol className="list-decimal pl-5 mt-2 space-y-2">{exercise.steps.map((step, index) => <li key={`${exercise.id}-${index}`}>{step}</li>)}</ol>
                    ) : <p className="mt-2">{exercise.description}</p>}
                    <a href={youtubeSearchUrl(exercise.name)} target="_blank" rel="noopener noreferrer" className="inline-block mt-2 text-brand hover:underline">Watch on YouTube</a>
                  </details>
                  <button
                    type="button"
                    onClick={() => onSelect(exercise)}
                    disabled={isAdded}
                    aria-label={isAdded ? `${exercise.name} already added` : `Add ${exercise.name} to workout`}
                    className="mt-auto flex items-center justify-center gap-2 py-2 px-3 rounded-lg border border-brand/30 text-brand hover:bg-brand/10 disabled:opacity-50 disabled:cursor-not-allowed cursor-pointer transition-colors"
                  >
                    <Plus size={16} /> {isAdded ? 'Added' : 'Add to workout'}
                  </button>
                </article>
              );
            })}
          </div>
          <div className="flex items-center justify-center gap-4">
            <button type="button" title="Previous page" aria-label="Previous page" disabled={currentPage === 0} onClick={() => setPageIndex(currentPage - 1)} className="p-2 text-muted disabled:opacity-30 hover:text-brand transition-colors cursor-pointer"><ChevronLeft size={20} /></button>
            <span className="text-sm text-muted">Page {currentPage + 1} of {pageCount}</span>
            <button type="button" title="Next page" aria-label="Next page" disabled={currentPage + 1 >= pageCount} onClick={() => setPageIndex(currentPage + 1)} className="p-2 text-muted disabled:opacity-30 hover:text-brand transition-colors cursor-pointer"><ChevronRight size={20} /></button>
          </div>
        </>
      )}
    </div>
  );
};

export default ExerciseBrowser;