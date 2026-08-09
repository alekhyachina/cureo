import './HowItWorks.css';

const STEPS = [
  {
    number: '01',
    title: 'Enter your health data',
    description:
      'Fill a short form per condition — vitals, symptoms, and lifestyle habits. Takes about two minutes.',
  },
  {
    number: '02',
    title: 'ML models analyze it',
    description:
      'Your data is securely queued and processed by trained prediction models purpose-built for each condition.',
  },
  {
    number: '03',
    title: 'Get your risk prediction',
    description:
      'See a clear risk result and probability score the moment your report is ready, with no jargon.',
  },
  {
    number: '04',
    title: 'Track trends & export',
    description:
      'Every result is saved to your history. Watch trends over time or export a clean PDF to share with your doctor.',
  },
];

export default function HowItWorks() {
  return (
    <section id="how-it-works" className="how">
      <div className="container">
        <div className="section-heading">
          <span className="eyebrow">How it works</span>
          <h2>From data to insight in four steps</h2>
          <p>The same flow behind every prediction, every time.</p>
        </div>

        <div className="how__steps">
          {STEPS.map((step) => (
            <div className="how__step" key={step.number}>
              <div className="how__step-number">{step.number}</div>
              <h3>{step.title}</h3>
              <p>{step.description}</p>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
