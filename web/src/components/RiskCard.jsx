import { Link } from 'react-router-dom';
import { getRiskTone } from '../data/diseaseConfig.js';
import DiseaseIcon from './DiseaseIcon.jsx';
import './RiskCard.css';

export default function RiskCard({ disease, data }) {
  const hasResult = Boolean(data?.predictionResult);
  const tone = hasResult ? getRiskTone(data.predictionResult) : 'unknown';
  // Set by the worker when a submitted value sat outside the model's training
  // distribution. The model still returns a number in that case, so the number
  // must not be presented as if it were trustworthy.
  const warnings = Array.isArray(data?.warnings) ? data.warnings : [];

  // Single wrapper element on purpose: Overview renders these straight into
  // `.overview-grid` (3 columns), so returning a fragment would make the
  // warning its own grid item — it would land beside the NEXT disease's card
  // and shift the rest of the row.
  return (
    <div className="risk-card-slot">
      <div className={`risk-card risk-card--${tone}`}>
        <div className="risk-card__icon">
          <DiseaseIcon icon={disease.icon} />
        </div>
        <div className="risk-card__body">
          <span className="risk-card__label">{disease.label}</span>
          {hasResult ? (
            <>
              <strong className="risk-card__probability">{data.predictedProbability}</strong>
              <span className="risk-card__result">{data.predictionResult}</span>
            </>
          ) : (
            <span className="risk-card__empty">No report yet</span>
          )}
        </div>
        <Link className="risk-card__cta" to={`/dashboard/predict/${disease.key}`}>
          {hasResult ? 'Re-check' : 'Get started'}
        </Link>
      </div>

      {warnings.length > 0 && (
        <div className="risk-card__warning" role="status">
          <strong>This estimate may not be reliable.</strong>
          <ul>
            {warnings.map((w) => (
              <li key={w}>{w}</li>
            ))}
          </ul>
          <span>
            The model was not trained on values like these, so it is
            extrapolating rather than predicting.
          </span>
        </div>
      )}
    </div>
  );
}
