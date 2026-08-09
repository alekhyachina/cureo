import { Link } from 'react-router-dom';
import './CtaBanner.css';

export default function CtaBanner() {
  return (
    <section id="cta" className="cta">
      <div className="container cta__inner">
        <h2>Ready to take control of your health?</h2>
        <p>
          Get your first risk assessment in minutes — no medical background
          required.
        </p>
        <Link to="/signup" className="btn btn-secondary cta__btn">
          Get Started Free
        </Link>
      </div>
    </section>
  );
}
