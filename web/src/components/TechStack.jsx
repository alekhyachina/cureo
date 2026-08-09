import './TechStack.css';

const STACK = [
  { label: 'Node.js + Express', detail: 'API & auth' },
  { label: 'MongoDB', detail: 'Data storage' },
  { label: 'TensorFlow / Keras', detail: 'Cardio risk model' },
  { label: 'scikit-learn', detail: 'Diabetes & lung models' },
  { label: 'BullMQ + Redis', detail: 'Async prediction queue' },
  { label: 'Ollama LLM', detail: 'Health chatbot' },
];

export default function TechStack() {
  return (
    <section id="about" className="tech">
      <div className="container">
        <div className="section-heading">
          <span className="eyebrow">Under the hood</span>
          <h2>Built on real machine learning, not guesswork</h2>
          <p>
            Every prediction runs through a purpose-trained model, queued and
            processed asynchronously so the app stays fast.
          </p>
        </div>

        <div className="tech__grid">
          {STACK.map((item) => (
            <div className="tech__badge" key={item.label}>
              <strong>{item.label}</strong>
              <span>{item.detail}</span>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
