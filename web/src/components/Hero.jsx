import { Link } from 'react-router-dom';
import heart from '../assets/heart.png';
import blood from '../assets/blood.png';
import lungs from '../assets/lungs.png';
import './Hero.css';

const MOCK_STATS = [
  { icon: heart, label: 'Heart Attack', value: 18, color: '#4fc3f7' },
  { icon: blood, label: 'Diabetes', value: 32, color: '#ffb74d' },
  { icon: lungs, label: 'Lung Cancer', value: 9, color: '#aed581' },
];

export default function Hero() {
  return (
    <section id="top" className="hero">
      <div className="container hero__inner">
        <div className="hero__copy">
          <span className="eyebrow">AI/ML-powered health platform</span>
          <h1>
            Know your health risks <span>before they know you.</span>
          </h1>
          <p>
            Cureo analyzes your health data with trained machine learning
            models to estimate your risk of heart attack, diabetes, and lung
            cancer &mdash; then turns it into a clear report and personalized
            guidance from your own AI health chatbot.
          </p>
          <div className="hero__actions">
            <Link to="/signup" className="btn btn-primary">
              Get Started Free
            </Link>
            <a href="#how-it-works" className="btn btn-secondary">
              See How It Works
            </a>
          </div>
          <div className="hero__proof">
            <div>
              <strong>3</strong>
              <span>ML risk models</span>
            </div>
            <div>
              <strong>24/7</strong>
              <span>AI health chatbot</span>
            </div>
            <div>
              <strong>100%</strong>
              <span>your data, your reports</span>
            </div>
          </div>
        </div>

        <div className="hero__visual">
          <div className="hero__card">
            <div className="hero__card-header">
              <span>Latest Risk Assessment</span>
              <span className="hero__card-dot" />
            </div>
            {MOCK_STATS.map((stat) => (
              <div className="hero__stat" key={stat.label}>
                <img src={stat.icon} alt="" />
                <div className="hero__stat-body">
                  <div className="hero__stat-top">
                    <span>{stat.label}</span>
                    <strong>{stat.value}%</strong>
                  </div>
                  <div className="hero__stat-track">
                    <div
                      className="hero__stat-fill"
                      style={{ width: `${stat.value}%`, background: stat.color }}
                    />
                  </div>
                </div>
              </div>
            ))}
          </div>
          <div className="hero__blob" />
        </div>
      </div>
    </section>
  );
}
