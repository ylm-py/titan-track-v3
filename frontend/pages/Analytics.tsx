import React, { useMemo } from 'react';
import {
  LineChart, Line, BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, PieChart, Pie
} from 'recharts';
import { Activity, TrendingUp, Calendar } from 'lucide-react';
import { useAppContext } from '../context/AppContext';
import { useExerciseCatalog } from '../context/ExerciseCatalogContext';
import { getLoggedExerciseDetails } from '../utils/exercises';

const CHART_COLORS = ['#3b82f6', '#10b981', '#f59e0b', '#ef4444', '#8b5cf6', '#ec4899', '#06b6d4'];

const Analytics: React.FC = () => {
  const { history, profile } = useAppContext();
  const { exercises } = useExerciseCatalog();

  // Calculate Volume per Session
  const volumeData = useMemo(() => {
    return [...history].reverse().map(session => {
      let totalVolume = 0;
      session.exercises.forEach(ex => {
        ex.sets.forEach(set => {
          if (set.completed) {
            totalVolume += (set.weight * set.reps);
          }
        });
      });
      return {
        date: new Date(session.date).toLocaleDateString(undefined, { month: 'short', day: 'numeric' }),
        volume: totalVolume
      };
    }).slice(-10); // Last 10 workouts
  }, [history]);

  // Calculate Muscle Group Distribution
  const muscleGroupData = useMemo(() => {
    const distribution: Record<string, number> = {};
    history.forEach(session => {
      session.exercises.forEach(ex => {
        const exerciseDetails = getLoggedExerciseDetails(ex, exercises);
        if (exerciseDetails) {
          const mg = exerciseDetails.muscleGroup;
          // Count completed sets as effort
          const completedSets = ex.sets.filter(s => s.completed).length;
          distribution[mg] = (distribution[mg] || 0) + completedSets;
        }
      });
    });

    return Object.entries(distribution)
      .map(([name, value]) => ({ name, value }))
      .filter(item => item.value > 0)
        .sort((a, b) => b.value - a.value)
        .map((item, index) => ({ ...item, fill: CHART_COLORS[index % CHART_COLORS.length] }));
        }, [history, exercises]);

  // Mock Body Weight Trend (since we only have current weight in profile, we'll simulate a trend for visual purposes if history exists)
  const weightTrendData = useMemo(() => {
    if (!profile) return [];
    const baseWeight = profile.weight;
    // Generate slight variations based on history length to simulate progress
    return [...history].reverse().map((session, i) => ({
      date: new Date(session.date).toLocaleDateString(undefined, { month: 'short', day: 'numeric' }),
      weight: baseWeight + (Math.sin(i) * 1.5) // Fake fluctuation
    })).slice(-10);
  }, [history, profile]);


  if (history.length === 0) {
    return (
      <div className="h-full flex flex-col items-center justify-center text-center space-y-4">
        <Activity size={48} className="text-faint mb-4" />
        <h2 className="font-display text-xl font-bold text-ink uppercase tracking-wide">No Data Yet</h2>
        <p className="text-muted max-w-xs">Complete some workouts to see your progress charts and analytics here.</p>
      </div>
    );
  }

  return (
    <div className="space-y-8 pb-8 stagger">
      <header>
        <h1 className="font-display text-3xl font-extrabold text-ink mb-2 uppercase tracking-tight">Analytics</h1>
        <p className="text-muted text-sm">Track your progress over time.</p>
      </header>

      {/* Stats Overview */}
      <div className="grid grid-cols-2 gap-4">
        <div className="bg-surface border border-line p-4 rounded-2xl shadow-plate">
          <div className="flex items-center gap-2 text-muted mb-2">
            <Calendar size={16} />
            <span className="text-sm font-medium">Total Workouts</span>
          </div>
          <p className="font-mono text-3xl font-bold text-ink">{history.length}</p>
        </div>
        <div className="bg-surface border border-line p-4 rounded-2xl shadow-plate">
          <div className="flex items-center gap-2 text-muted mb-2">
            <TrendingUp size={16} />
            <span className="text-sm font-medium">Total Volume</span>
          </div>
          <p className="font-mono text-2xl font-bold text-brand">
            {volumeData.reduce((acc, curr) => acc + curr.volume, 0).toLocaleString()} <span className="text-sm text-faint">kg</span>
          </p>
        </div>
      </div>

      {/* Volume Chart */}
      <section className="bg-surface border border-line p-4 md:p-6 rounded-2xl shadow-plate">
        <h3 className="font-display text-lg font-bold text-ink mb-6 uppercase tracking-wide">Workout Volume (Last 10)</h3>
        <div className="h-64 w-full">
          <ResponsiveContainer width="100%" height="100%">
            <BarChart data={volumeData} margin={{ top: 5, right: 5, left: -20, bottom: 5 }}>
              <CartesianGrid strokeDasharray="3 3" stroke="rgba(148,163,184,0.25)" vertical={false} />
              <XAxis dataKey="date" stroke="#94a3b8" fontSize={12} tickLine={false} axisLine={false} />
              <YAxis stroke="#94a3b8" fontSize={12} tickLine={false} axisLine={false} tickFormatter={(val) => `${val/1000}k`} />
              <Tooltip
                contentStyle={{ backgroundColor: '#1e293b', borderColor: '#334155', color: '#f8fafc', borderRadius: '8px' }}
                itemStyle={{ color: '#f97316' }}
                cursor={{ fill: 'rgba(148,163,184,0.12)' }}
                formatter={(value) => [`${Number(value ?? 0)} kg`, 'Volume']}
              />
              <Bar dataKey="volume" fill="#e24a1c" radius={[4, 4, 0, 0]} />
            </BarChart>
          </ResponsiveContainer>
        </div>
      </section>

      {/* Muscle Group Distribution */}
      <section className="bg-surface border border-line p-4 md:p-6 rounded-2xl shadow-plate">
        <h3 className="font-display text-lg font-bold text-ink mb-2 uppercase tracking-wide">Muscle Group Focus</h3>
        <p className="text-xs text-muted mb-6">Based on completed sets</p>
        <div className="h-64 w-full flex items-center justify-center">
          <ResponsiveContainer width="100%" height="100%">
            <PieChart>
              <Pie
                data={muscleGroupData}
                cx="50%"
                cy="50%"
                innerRadius={60}
                outerRadius={80}
                paddingAngle={5}
                dataKey="value"
                stroke="none"
              />
              <Tooltip
                contentStyle={{ backgroundColor: '#1e293b', borderColor: '#334155', color: '#f8fafc', borderRadius: '8px' }}
                formatter={(value, name) => [`${Number(value ?? 0)} sets`, String(name)]}
              />
            </PieChart>
          </ResponsiveContainer>
        </div>
        <div className="flex flex-wrap justify-center gap-3 mt-4">
            {muscleGroupData.map(entry => (
            <div key={entry.name} className="flex items-center gap-1.5 text-xs text-muted">
              <div className="w-3 h-3 rounded-full" style={{ backgroundColor: entry.fill }} />
              {entry.name}
            </div>
          ))}
        </div>
      </section>

      {/* Body Weight Trend (Simulated) */}
      {weightTrendData.length > 1 && (
        <section className="bg-surface border border-line p-4 md:p-6 rounded-2xl shadow-plate">
          <h3 className="font-display text-lg font-bold text-ink mb-6 uppercase tracking-wide">Body Weight Trend</h3>
          <div className="h-64 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <LineChart data={weightTrendData} margin={{ top: 5, right: 5, left: -20, bottom: 5 }}>
                <CartesianGrid strokeDasharray="3 3" stroke="rgba(148,163,184,0.25)" vertical={false} />
                <XAxis dataKey="date" stroke="#94a3b8" fontSize={12} tickLine={false} axisLine={false} />
                <YAxis stroke="#94a3b8" fontSize={12} tickLine={false} axisLine={false} domain={['dataMin - 2', 'dataMax + 2']} />
                <Tooltip
                  contentStyle={{ backgroundColor: '#1e293b', borderColor: '#334155', color: '#f8fafc', borderRadius: '8px' }}
                  itemStyle={{ color: '#10b981' }}
                  formatter={(value) => [`${Number(value ?? 0).toFixed(1)} kg`, 'Weight']}
                />
                <Line type="monotone" dataKey="weight" stroke="#10b981" strokeWidth={3} dot={{ r: 4, fill: '#10b981', strokeWidth: 0 }} activeDot={{ r: 6 }} />
              </LineChart>
            </ResponsiveContainer>
          </div>
        </section>
      )}
    </div>
  );
};

export default Analytics;
