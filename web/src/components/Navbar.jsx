import { Link } from 'react-router-dom';
import logo from '../assets/logo.png';
import './Navbar.css';

const NAV_LINKS = [
  { label: 'Features', href: '#features' },
  { label: 'How It Works', href: '#how-it-works' },
  { label: 'About', href: '#about' },
];

export default function Navbar() {
  return (
    <header className="navbar">
      <div className="container navbar__inner">
        <Link to="/" className="navbar__brand">
          <img src={logo} alt="" className="navbar__logo" />
          <span>Cureo</span>
        </Link>

        <nav className="navbar__links">
          {NAV_LINKS.map((link) => (
            <a key={link.href} href={link.href}>
              {link.label}
            </a>
          ))}
        </nav>

        <div className="navbar__actions">
          <Link to="/login" className="navbar__login">
            Log In
          </Link>
          <Link to="/signup" className="btn btn-primary navbar__cta">
            Try Cureo
          </Link>
        </div>
      </div>
    </header>
  );
}
