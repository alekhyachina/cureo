import { useEffect, useState } from 'react';
import { useParams } from 'react-router-dom';
import { X } from 'lucide-react';
import { DISEASES, getRiskTone } from '../../data/diseaseConfig.js';
import { fetchReportList, deleteReport } from '../../api/predictions.js';
import DiseaseIcon from '../../components/DiseaseIcon.jsx';
import './Dashboard.css';

function formatDate(value) {
  if (!value) return 'Unknown date';
  return new Date(value).toLocaleString(undefined, {
    dateStyle: 'medium',
    timeStyle: 'short',
  });
}

function formatFieldValue(field, rawValue) {
  if (field.type === 'select') {
    const match = field.options.find((opt) => Number(opt.value) === Number(rawValue));
    return match ? match.label : rawValue;
  }
  return rawValue;
}

export default function Reports() {
  const { disease: diseaseKey } = useParams();
  const disease = DISEASES[diseaseKey];

  const [reports, setReports] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [selected, setSelected] = useState(null);
  const [deletingId, setDeletingId] = useState(null);

  useEffect(() => {
    if (!disease) return;
    let cancelled = false;

    async function load() {
      setLoading(true);
      setError('');
      try {
        const data = await fetchReportList(disease);
        if (!cancelled) setReports(data[disease.listKey] || []);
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
  }, [diseaseKey]); // eslint-disable-line react-hooks/exhaustive-deps

  if (!disease) {
    return (
      <div className="dashboard-page">
        <p>Unknown report type.</p>
      </div>
    );
  }

  async function handleDelete(reportId) {
    // Deleting a health record is permanent — the server hard-deletes the
    // document — and the Delete button sits next to View with the same styling,
    // so a misclick destroyed data with no undo and no confirmation.
    const confirmed = window.confirm(
      'Permanently delete this report?\n\nThis cannot be undone, and the record will be removed from your history and trends.',
    );
    if (!confirmed) return;

    setDeletingId(reportId);
    setError('');
    try {
      await deleteReport(disease, reportId);
      setReports((prev) => prev.filter((report) => report._id !== reportId));
      if (selected?._id === reportId) setSelected(null);
    } catch (err) {
      setError(err.message);
    } finally {
      setDeletingId(null);
    }
  }

  return (
    <div className="dashboard-page">
      <div className="predict-page__title">
        <DiseaseIcon icon={disease.icon} />
        <h1>{disease.label} Reports</h1>
      </div>

      {error && <div className="dashboard-alert">{error}</div>}

      {loading ? (
        <div className="page-loading">
          <div className="spinner" />
        </div>
      ) : reports.length === 0 ? (
        <div className="dashboard-card empty-state">No reports yet. Run a prediction to see it here.</div>
      ) : (
        <div className="reports-list">
          {reports.map((report) => {
            const tone = report.predictionResult ? getRiskTone(report.predictionResult) : 'unknown';
            return (
              <div className="report-row" key={report._id}>
                <div className="report-row__meta">
                  <span className="report-row__date">{formatDate(report.createdAt)}</span>
                  <span className={`report-row__result report-row__result--${tone}`}>
                    {report.predictionResult
                      ? `${report.predictionResult} (${report.predictedProbability})`
                      : 'Prediction pending'}
                  </span>
                </div>
                <div className="report-row__actions">
                  <button type="button" onClick={() => setSelected(report)}>
                    View
                  </button>
                  <button
                    type="button"
                    className="report-row__delete"
                    onClick={() => handleDelete(report._id)}
                    disabled={deletingId === report._id}
                  >
                    {deletingId === report._id ? 'Deleting…' : 'Delete'}
                  </button>
                </div>
              </div>
            );
          })}
        </div>
      )}

      {selected && (
        <div className="report-detail-backdrop" onClick={() => setSelected(null)}>
          <div className="report-detail" onClick={(e) => e.stopPropagation()}>
            <div className="report-detail__header">
              <h2>{disease.label} Report</h2>
              <button type="button" onClick={() => setSelected(null)} aria-label="Close">
                <X size={16} />
              </button>
            </div>

            <dl>
              <dt>Date</dt>
              <dd>{formatDate(selected.createdAt)}</dd>
              {disease.fields.map((field) => (
                <div key={field.key} style={{ display: 'contents' }}>
                  <dt>{field.label}</dt>
                  <dd>{formatFieldValue(field, selected[field.key])}</dd>
                </div>
              ))}
              <dt>Predicted Probability</dt>
              <dd>{selected.predictedProbability || 'N/A'}</dd>
              <dt>Prediction Result</dt>
              <dd>{selected.predictionResult || 'N/A'}</dd>
            </dl>

            <div className="report-detail__actions">
              <button type="button" className="btn btn-primary" onClick={() => window.print()}>
                Print / Save as PDF
              </button>
              <button type="button" className="btn btn-secondary" onClick={() => setSelected(null)}>
                Close
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
