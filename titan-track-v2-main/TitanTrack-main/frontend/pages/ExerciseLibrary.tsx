import React from 'react';
import { Link } from 'react-router-dom';
import ExerciseBrowser from '../components/ExerciseBrowser';
import { useAppContext } from '../context/AppContext';

const ExerciseLibrary: React.FC = () => {
  const { activeWorkout, addExerciseToWorkout } = useAppContext();

  return (
    <div className="space-y-6">
      <header>
        <h1 className="text-2xl font-bold text-white mb-2">Exercise Library</h1>
        {activeWorkout && <Link to="/workout" className="text-brand-light text-sm">Continue workout ({activeWorkout.exercises.length} exercises)</Link>}
      </header>
      <ExerciseBrowser onSelect={addExerciseToWorkout} selectedIds={activeWorkout?.exercises.map(exercise => exercise.exerciseId) ?? []} />
    </div>
  );
};

export default ExerciseLibrary;
