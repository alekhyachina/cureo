import { useEffect, useMemo, useState } from 'react';
import { DISEASE_LIST } from '../../data/diseaseConfig.js';
import { fetchAllReports } from '../../api/predictions.js';
import TrendChart from '../../components/TrendChart.jsx';
import Calendar, { toDateKey } from '../../components/Calendar.jsx';
import './Dashboard.css';

const LIST_KEY_BY_DISEASE = {
  cardio: 'cardioDataList',
  diabetes: 'diaDataList',
  lung: 'lungDataList',
};

export default function Trends() {
  const [data, setData] = useState({ cardio: [], diabetes: [], lung: [] });
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [selectedDate, setSelectedDate] = useState(null);

  useEffect(() => {
    let cancelled = false;

    async function load() {
      setLoading(true);
      setError('');
      try {
        const res = await fetchAllReports();
        if (cancelled) return;
        const next = {};
        DISEASE_LIST.forEach((disease) => {
          next[disease.key] = res[LIST_KEY_BY_DISEASE[disease.key]] || [];
        });
        setData(next);
      } catch (err) {
        if (!cancelled) setError(err.message);
      } finally {
        if (!cancelled) setLoading(false);
      }
    }

    load();
    return () => {
      cancelled = true;
    };
  }, []);

  const markedDates = useMemo(() => {
    const map = new Map();
    DISEASE_LIST.forEach((disease) => {
      (data[disease.key] || []).forEach((report) => {
        if (!report.createdAt) return;
        const key = toDateKey(new Date(report.createdAt));
        const list = map.get(key) || [];
        list.push({ disease, report });
        map.set(key, list);
      });
    });
    return map;
  }, [data]);

  const selectedReports = selectedDate ? markedDates.get(selectedDate) || [] : [];

  return (
    <div className="dashboard-page">
      <div className="dashboard-page__header">
        <h1>Trends &amp; Calendar</h1>
        <p>Track how your risk scores change over time, and jump to any day you generated a report.</p>
      </div>

      {error && <div className="dashboard-alert">{error}</div>}

      {loading ? (
        <div className="page-loading">
          <div className="spinner" />
        </div>
      ) : (
        <div className="trends-grid">
          <div className="dashboard-card">
            <Calendar markedDates={markedDates} selectedDate={selectedDate} onSelectDate={setSelectedDate} />

            {selectedDate && (
              <div className="calendar-day-detail">
                <h3>{selectedDate}</h3>
                {selectedReports.length === 0 ? (
                  <p>No reports on this day.</p>
                ) : (
                  <ul>
                    {selectedReports.map(({ disease, report }) => (
                      <li key={report._id}>
                        <strong>{disease.label}:</strong>{' '}
                        {report.predictionResult
                          ? `${report.predictionResult} (${report.predictedProbability})`
                          : 'Prediction pending'}
                      </li>
                    ))}
                  </ul>
                )}
              </div>
            )}
          </div>

          {DISEASE_LIST.map((disease) => (
            <div className="dashboard-card trends-section" key={disease.key}>
              <h2>{disease.label} Trend</h2>
              <TrendChart disease={disease} dataList={data[disease.key]} />
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
