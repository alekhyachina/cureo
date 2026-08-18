import { useEffect, useState } from 'react';
import { useParams, Link } from 'react-router-dom';
import { DISEASES } from '../../data/diseaseConfig.js';
import { submitData, runPrediction, fetchLatestCard } from '../../api/predictions.js';
import { useNotifications } from '../../context/NotificationContext.jsx';
import PredictForm from '../../components/PredictForm.jsx';
import RiskCard from '../../components/RiskCard.jsx';
import DiseaseIcon from '../../components/DiseaseIcon.jsx';
import './Dashboard.css';

const STATUS_LABELS = {
  queued: 'Prediction job queued…',
  waiting: 'Waiting in the queue…',
  active: 'Running the ML model…',
  delayed: 'Retrying…',
  completed: 'Prediction ready!',
};

function emptyValues(disease) {
  const values = {};
  disease.fields.forEach((field) => {
    values[field.key] = '';
  });
  return values;
}

export default function Predict() {
  const { disease: diseaseKey } = useParams();
  const disease = DISEASES[diseaseKey];
  const { addNotification } = useNotifications();

  const [values, setValues] = useState(() => (disease ? emptyValues(disease) : {}));
  const [phase, setPhase] = useState('idle'); // idle | working | done | timeout | error
  const [statusText, setStatusText] = useState('');
  const [errorMsg, setErrorMsg] = useState('');
  const [result, setResult] = useState(null);

  useEffect(() => {
    if (disease) setValues(emptyValues(disease));
    setPhase('idle');
    setResult(null);
    setErrorMsg('');
  }, [diseaseKey]); // eslint-disable-line react-hooks/exhaustive-deps

  if (!disease) {
    return (
      <div className="dashboard-page">
        <p>Unknown prediction type.</p>
      </div>
    );
  }

  function handleChange(key, value) {
    setValues((prev) => ({ ...prev, [key]: value }));
  }

  async function handleSubmit(e) {
    e.preventDefault();

    // Cross-field checks the browser cannot express with min/max alone
    // (e.g. systolic must exceed diastolic — each is valid on its own).
    const crossFieldError = disease.validate?.(values);
    if (crossFieldError) {
      setErrorMsg(crossFieldError);
      setPhase('error');
      return;
    }

    setPhase('working');
    setErrorMsg('');
    setStatusText('Submitting your data…');

    try {
      await submitData(disease, values);
      const outcome = await runPrediction(disease, {
        onStatusChange: (state) => setStatusText(STATUS_LABELS[state] || `Status: ${state}`),
      });

      if (outcome.state === 'timeout') {
        setPhase('timeout');
        return;
      }

      const card = await fetchLatestCard(disease);
      setResult(card?.[disease.dataKey] ?? null);
      setPhase('done');
      addNotification(
        'New Report Available',
        `Your latest ${disease.label.toLowerCase()} analysis report is ready.`,
        { disease: disease.key },
      );
    } catch (err) {
      setErrorMsg(err.message);
      setPhase('error');
    }
  }

  function handleReset() {
    setValues(emptyValues(disease));
    setPhase('idle');
    setResult(null);
    setErrorMsg('');
  }

  return (
    <div className="dashboard-page">
      <div className="predict-page__title">
        <DiseaseIcon icon={disease.icon} />
        <h1>{disease.label} Risk Check</h1>
      </div>
      <p className="dashboard-page__header-sub">
        Fill in your details below and Cureo will run the {disease.label.toLowerCase()} risk model.
      </p>

      {phase === 'working' && (
        <div className="predict-status">
          <div className="spinner" />
          {statusText}
        </div>
      )}

      {phase === 'timeout' && (
        <div className="predict-status predict-status--warning">
          Still processing — this can happen if the prediction worker or Redis
          isn&rsquo;t running locally. Check{' '}
          <Link to={`/dashboard/reports/${disease.key}`}>Reports</Link> again in a bit.
        </div>
      )}

      {phase === 'error' && <div className="predict-status predict-status--error">{errorMsg}</div>}

      {phase === 'done' && result ? (
        <div className="predict-result">
          <RiskCard disease={disease} data={result} />
          <div style={{ marginTop: 16, display: 'flex', gap: 12 }}>
            <button type="button" className="btn btn-secondary" onClick={handleReset}>
              Run Another Check
            </button>
            <Link className="btn btn-primary" to={`/dashboard/reports/${disease.key}`}>
              View Full Report
            </Link>
          </div>
        </div>
      ) : (
        <div className="dashboard-card">
          <PredictForm
            fields={disease.fields}
            values={values}
            onChange={handleChange}
            onSubmit={handleSubmit}
            submitting={phase === 'working'}
          />
        </div>
      )}
    </div>
  );
}
