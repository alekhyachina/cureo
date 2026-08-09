import { Link } from 'react-router-dom';
import { getRiskTone } from '../data/diseaseConfig.js';
import DiseaseIcon from './DiseaseIcon.jsx';
import './RiskCard.css';

export default function RiskCard({ disease, data }) {
  const hasResult = Boolean(data?.predictionResult);
  const tone = hasResult ? getRiskTone(data.predictionResult) : 'unknown';

  return (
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
  );
}
