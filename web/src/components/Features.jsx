import { Bot, LineChart, Users } from 'lucide-react';
import heart from '../assets/heart.png';
import blood from '../assets/blood.png';
import lungs from '../assets/lungs.png';
import './Features.css';

const FEATURES = [
  {
    image: heart,
    title: 'Heart Attack Risk Prediction',
    description:
      'A trained neural network estimates your cardiovascular risk from vitals like blood pressure, cholesterol, and lifestyle factors.',
  },
  {
    image: blood,
    title: 'Diabetes Risk Prediction',
    description:
      'A random forest model screens for early diabetes indicators — polyuria, fatigue, sudden weight loss, and more.',
  },
  {
    image: lungs,
    title: 'Lung Cancer Risk Prediction',
    description:
      'Assess lung cancer risk from smoking history, respiratory symptoms, and other clinical signals.',
  },
  {
    Icon: Bot,
    title: 'AI Health Chatbot',
    description:
      'A context-aware assistant that knows your latest results and answers health questions in plain language, instantly.',
  },
  {
    Icon: LineChart,
    title: 'Trends & PDF Reports',
    description:
      'Every prediction is saved to your history with trend charts, so you can track change over time and export a shareable PDF report.',
  },
  {
    Icon: Users,
    title: 'Family Accounts',
    description:
      'Link accounts for the people you care about, switch between linked profiles, and keep everyone’s health on one dashboard.',
  },
];

export default function Features() {
  return (
    <section id="features">
      <div className="container">
        <div className="section-heading">
          <span className="eyebrow">What Cureo does</span>
          <h2>Everything you need to stay ahead of your health</h2>
          <p>
            Three specialized ML models, an AI assistant, and reporting tools
            &mdash; built into one simple flow.
          </p>
        </div>

        <div className="features-grid">
          {FEATURES.map((feature) => (
            <div className="feature-card" key={feature.title}>
              <div className="feature-card__icon">
                {feature.image ? <img src={feature.image} alt="" /> : <feature.Icon size={24} />}
              </div>
              <h3>{feature.title}</h3>
              <p>{feature.description}</p>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
