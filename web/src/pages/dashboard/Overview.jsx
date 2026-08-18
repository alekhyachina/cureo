import { useEffect, useState } from 'react';
import { useAuth } from '../../context/AuthContext.jsx';
import { DISEASE_LIST } from '../../data/diseaseConfig.js';
import { fetchLatestCard } from '../../api/predictions.js';
import RiskCard from '../../components/RiskCard.jsx';
import './Dashboard.css';

export default function Overview() {
  const { user } = useAuth();
  const [cards, setCards] = useState({});
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    let cancelled = false;

    async function loadAll() {
      setLoading(true);
      setError('');
      try {
        // allSettled, not all: Promise.all rejects on the FIRST failure, so a
        // single failing disease endpoint left `cards` empty and every card
        // rendered "No report yet" — telling a user with real reports that they
        // have none. Each disease now succeeds or fails independently.
        const results = await Promise.allSettled(
          DISEASE_LIST.map((disease) => fetchLatestCard(disease)),
        );
        if (cancelled) return;
        const next = {};
        const failed = [];
        DISEASE_LIST.forEach((disease, index) => {
          const outcome = results[index];
          if (outcome.status === 'fulfilled') {
            next[disease.key] = outcome.value?.[disease.dataKey] ?? null;
          } else {
            next[disease.key] = null;
            failed.push(disease.label);
            console.error(`[overview] ${disease.key} card failed:`, outcome.reason);
          }
        });
        setCards(next);
        if (failed.length) {
          setError(`Could not load: ${failed.join(', ')}. Other results are shown.`);
        }
      } catch (err) {
        if (!cancelled) setError(err.message);
      } finally {
        if (!cancelled) setLoading(false);
      }
    }

    loadAll();
    return () => {
      cancelled = true;
    };
  }, []);

  return (
    <div className="dashboard-page">
      <div className="dashboard-page__header">
        <h1>Welcome back, {user?.fullName?.split(' ')[0] || 'there'}</h1>
        <p>Here&rsquo;s your latest health risk snapshot.</p>
      </div>

      {error && <div className="dashboard-alert">{error}</div>}

      {loading ? (
        <div className="page-loading">
          <div className="spinner" />
        </div>
      ) : (
        <div className="overview-grid">
          {DISEASE_LIST.map((disease) => (
            <RiskCard key={disease.key} disease={disease} data={cards[disease.key]} />
          ))}
        </div>
      )}
    </div>
  );
}
