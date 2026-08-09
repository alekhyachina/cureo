import logo from '../assets/logo.png';
import './Footer.css';

export default function Footer() {
  return (
    <footer className="footer">
      <div className="container footer__inner">
        <div className="footer__brand">
          <img src={logo} alt="" />
          <div>
            <strong>Cureo</strong>
            <p>Where health meets intelligence.</p>
          </div>
        </div>

        <nav className="footer__links">
          <a href="#features">Features</a>
          <a href="#how-it-works">How It Works</a>
          <a href="#about">About</a>
        </nav>

        <p className="footer__copy">
          &copy; {new Date().getFullYear()} Cureo. All rights reserved.
        </p>
      </div>
    </footer>
  );
}
