import {
  BarChart,
  Bar,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  ResponsiveContainer,
  ReferenceLine,
} from 'recharts';
import { parseProbability } from '../data/diseaseConfig.js';
import './TrendChart.css';

export default function TrendChart({ disease, dataList = [] }) {
  // Backend returns newest-first (sorted by createdAt desc); reverse so the
  // chart reads chronologically left-to-right, same idea as the Flutter
  // app's fl_chart trend view (lib/features/report/screens/Chart.dart).
  const chartData = [...dataList].reverse().map((entry) => ({
    date: entry.createdAt
      ? new Date(entry.createdAt).toLocaleDateString(undefined, { month: 'short', day: 'numeric' })
      : '',
    probability: parseProbability(entry.predictedProbability),
  }));

  if (chartData.length === 0) {
    return <div className="trend-chart trend-chart--empty">No data yet for {disease.label}.</div>;
  }

  return (
    <div className="trend-chart">
      <ResponsiveContainer width="100%" height={240}>
        <BarChart data={chartData} margin={{ top: 8, right: 16, left: -12, bottom: 0 }}>
          <CartesianGrid strokeDasharray="3 3" stroke="#d9ece9" />
          <XAxis dataKey="date" tick={{ fontSize: 11 }} />
          <YAxis domain={[0, 100]} tick={{ fontSize: 11 }} unit="%" />
          <Tooltip formatter={(value) => [`${value}%`, 'Probability']} />
          <ReferenceLine
            y={disease.threshold}
            stroke="#e53935"
            strokeDasharray="6 4"
            label={{ value: 'Risk threshold', position: 'insideTopRight', fontSize: 10, fill: '#e53935' }}
          />
          <Bar dataKey="probability" fill="#009688" radius={[4, 4, 0, 0]} />
        </BarChart>
      </ResponsiveContainer>
    </div>
  );
}
