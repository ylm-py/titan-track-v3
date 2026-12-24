import React, { lazy, Suspense } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import { ChevronLeft, TrendingUp } from 'lucide-react';
import ExerciseGuide from '../components/ExerciseGuide';
import { useAppContext } from '../context/AppContext';
import { useExerciseCatalog } from '../context/ExerciseCatalogContext';
import {
  bestOneRepMax, entryVolume, getExerciseEntries, getExerciseRecords, isBodyweightOnly, mostReps,
} from '../utils/exerciseHistory';
import { estimateOneRepMax, getLoggedExerciseDetails } from '../utils/exercises';
import { formatKg, formatNumber } from '../utils/format';

const StrengthChart = lazy(() => import('../components/StrengthChart'));

const formatDay = (date: string): string =>
  new Date(date).toLocaleDateString(undefined, { day: 'numeric', month: 'short', year: 'numeric' });

const RecordRow: React.FC<{ title: string; detail?: string; value: string; date: string }> = ({ title, detail, value, date }) => (
  <div className="flex items-baseline justify-between gap-4 py-3 border-t border-line first:border-t-0 first:pt-0 last:pb-0">
    <div className="min-w-0">
      <p className="text-sm font-medium text-ink">{title}</p>
      <p className="text-xs text-muted mt-0.5">{[detail, formatDay(date)].filter(Boolean).join(' · ')}</p>
    </div>
    <p className="font-mono font-bold text-brand shrink-0">{value}</p>
  </div>
);

const Card: React.FC<{ title: string; subtitle?: string; children: React.ReactNode }> = ({ title, subtitle, children }) => (
  <section className="bg-surface border border-line p-4 md:p-6 rounded-2xl shadow-plate">
    <h2 className="font-display text-lg font-bold text-ink uppercase tracking-wide">{title}</h2>
    {subtitle && <p className="text-xs text-muted mt-1">{subtitle}</p>}
    <div className="mt-4">{children}</div>
  </section>
);

// One exercise: its records, strength over time, how to do it and every past workout.
const ExerciseDetail: React.FC = () => {
  const { exerciseId = '' } = useParams();
  const { history, activeWorkout } = useAppContext();
  const { exercises } = useExerciseCatalog();
  const navigate = useNavigate();

  const catalogExercise = exercises.find(exercise => exercise.id === exerciseId);
  const logged = [...(activeWorkout ? [activeWorkout] : []), ...history]
    .flatMap(session => session.exercises)
    .find(exercise => exercise.exerciseId === exerciseId);
  const name = logged ? getLoggedExerciseDetails(logged, exercises).name : catalogExercise?.name ?? 'Exercise';

  const entries = getExerciseEntries(history, exerciseId);
  const records = getExerciseRecords(entries);
  const showsReps = isBodyweightOnly(entries);
  const chartData = [...entries].reverse().map(entry => ({
    id: entry.id,
    date: new Date(entry.date).toLocaleDateString(undefined, { month: 'short', day: 'numeric' }),
    workout: entry.workoutName,
    value: showsReps ? mostReps(entry) : bestOneRepMax(entry),
  }));

  return (
    <div className="space-y-6 pb-8 stagger">
      <header className="flex items-start gap-3">
        <button type="button" aria-label="Back" title="Back" onClick={() => navigate(-1)} className="p-2 bg-surface rounded-full text-muted hover:text-brand cursor-pointer transition-colors shrink-0">
          <ChevronLeft size={22} />
        </button>
        <div className="min-w-0">
          <h1 className="font-display text-3xl font-extrabold text-ink uppercase tracking-tight break-words">{name}</h1>
          {catalogExercise?.target && (
            <p className="text-sm text-muted mt-1">
              <span className="font-semibold text-brand capitalize">{catalogExercise.target}</span>
              {catalogExercise.secondaryMuscles?.length ? ` · also ${catalogExercise.secondaryMuscles.join(', ')}` : ''}
            </p>
          )}
        </div>
      </header>

      {entries.length === 0 ? (
        <div className="bg-surface border border-line rounded-2xl shadow-plate text-center py-10 px-6">
          <TrendingUp size={32} className="mx-auto text-faint mb-3" />
          <p className="font-medium text-muted">Nothing logged yet</p>
          <p className="text-sm text-faint mt-1">Records and charts start after your first workout with it.</p>
        </div>
      ) : (
        <>
          <Card title="Records">
            {showsReps && records.mostReps && (
              <RecordRow title="Most reps" value={String(records.mostReps.set.reps)} date={records.mostReps.date} />
            )}
            {!showsReps && records.strongest && (
              <RecordRow
                title="Best estimated 1RM"
                detail={`from ${formatNumber(records.strongest.set.weight, 2)} kg × ${records.strongest.set.reps}`}
                value={formatKg(estimateOneRepMax(records.strongest.set.weight, records.strongest.set.reps))}
                date={records.strongest.date}
              />
            )}
            {!showsReps && records.heaviest && (
              <RecordRow title="Heaviest set" value={`${formatNumber(records.heaviest.set.weight, 2)} kg × ${records.heaviest.set.reps}`} date={records.heaviest.date} />
            )}
            {!showsReps && records.mostVolume && (
              <RecordRow title="Most volume in a workout" value={formatKg(entryVolume(records.mostVolume))} date={records.mostVolume.date} />
            )}
          </Card>

          <Card
            title={showsReps ? 'Reps over time' : 'Strength over time'}
            subtitle={showsReps ? 'Best set of each workout' : 'Best estimated 1RM of each workout'}
          >
            {chartData.length > 1 ? (
              <Suspense fallback={<div className="h-64" />}>
                <StrengthChart data={chartData} showsReps={showsReps} />
              </Suspense>
            ) : <p className="text-sm text-muted">Two workouts start the chart.</p>}
          </Card>
        </>
      )}

      <section className="bg-surface border border-line rounded-2xl shadow-plate overflow-hidden">
        <ExerciseGuide exerciseId={exerciseId} name={name} steps={catalogExercise?.steps} />
      </section>

      {entries.length > 0 && (
        <Card title="Past workouts">
          <ul>
            {entries.map(entry => (
              <li key={entry.id} className="py-3 border-t border-line first:border-t-0 first:pt-0 last:pb-0">
                <div className="flex items-baseline justify-between gap-4">
                  <span className="text-sm font-medium text-ink">{formatDay(entry.date)}</span>
                  <span className="text-xs text-muted truncate">{entry.workoutName}</span>
                </div>
                <p className="font-mono text-sm text-muted mt-1 flex flex-wrap gap-x-3">
                  {entry.sets.map(set => <span key={set.id}>{formatNumber(set.weight, 2)}×{set.reps}</span>)}
                </p>
              </li>
            ))}
          </ul>
        </Card>
      )}
    </div>
  );
};

export default ExerciseDetail;
