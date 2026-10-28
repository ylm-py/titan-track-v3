import React from 'react';
import { Link } from 'react-router-dom';
import ExerciseBrowser from '../components/ExerciseBrowser';
import { useAppContext } from '../context/AppContext';

const ExerciseLibrary: React.FC = () => {
  const { activeWorkout, addExerciseToWorkout } = useAppContext();

  return (
    <div className="space-y-6 stagger">
      <header>
        <h1 className="font-display text-3xl font-extrabold text-ink mb-2 uppercase tracking-tight">Exercise Library</h1>
        {activeWorkout && <Link to="/workout" className="text-brand text-sm font-medium hover:underline">Continue workout ({activeWorkout.exercises.length} exercises)</Link>}
      </header>
      <ExerciseBrowser onSelect={addExerciseToWorkout} selectedIds={activeWorkout?.exercises.map(exercise => exercise.exerciseId) ?? []} />
    </div>
  );
};

export default ExerciseLibrary;
