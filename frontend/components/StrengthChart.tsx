import React from 'react';
import { CartesianGrid, Line, LineChart, ResponsiveContainer, Tooltip, XAxis, YAxis } from 'recharts';
import { formatCompact, formatKg } from '../utils/format';

interface StrengthPoint {
  id: string;
  date: string;
  workout: string;
  value: number;
}

// One dot per workout, oldest first. Points are keyed by workout, since two can share a day.
const StrengthChart: React.FC<{ data: StrengthPoint[]; showsReps: boolean }> = ({ data, showsReps }) => {
  const dates = new Map(data.map(point => [point.id, point]));
  const values = data.map(point => point.value);
  const lowest = Math.min(...values);
  const highest = Math.max(...values);
  const margin = Math.max(1, (highest - lowest) * 0.2);
  return (
    <div className="h-64 w-full">
      <ResponsiveContainer width="100%" height="100%">
        <LineChart data={data} margin={{ top: 5, right: 12, left: -20, bottom: 5 }}>
          <CartesianGrid stroke="rgba(148,163,184,0.25)" vertical={false} />
          <XAxis dataKey="id" stroke="#94a3b8" fontSize={12} tickLine={false} axisLine={false} minTickGap={24} tickFormatter={id => dates.get(String(id))?.date ?? ''} />
          <YAxis
            stroke="#94a3b8"
            fontSize={12}
            tickLine={false}
            axisLine={false}
            allowDecimals={false}
            domain={[Math.max(0, Math.floor(lowest - margin)), Math.ceil(highest + margin)]}
            tickFormatter={formatCompact}
          />
          <Tooltip
            contentStyle={{ backgroundColor: '#1e293b', borderColor: '#334155', color: '#f8fafc', borderRadius: '8px' }}
            itemStyle={{ color: '#f97316' }}
            labelFormatter={id => {
              const point = dates.get(String(id));
              return point ? `${point.date} · ${point.workout}` : '';
            }}
            formatter={value => [showsReps ? `${Number(value ?? 0)} reps` : formatKg(Number(value ?? 0)), showsReps ? 'Best set' : 'Est. 1RM']}
          />
          <Line type="monotone" dataKey="value" stroke="#e24a1c" strokeWidth={2} dot={{ r: 4, fill: '#e24a1c', strokeWidth: 0 }} activeDot={{ r: 6 }} />
        </LineChart>
      </ResponsiveContainer>
    </div>
  );
};

export default StrengthChart;
