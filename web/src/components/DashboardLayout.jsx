import { useState } from 'react';
import { NavLink, Outlet, useNavigate } from 'react-router-dom';
import { Menu, MessageCircle, User, Pencil } from 'lucide-react';
import { useAuth } from '../context/AuthContext.jsx';
import { DISEASE_LIST } from '../data/diseaseConfig.js';
import { useAvatar } from '../hooks/useAvatar.js';
import { getAvatarSrc } from '../data/avatars.js';
import DiseaseIcon from './DiseaseIcon.jsx';
import Chatbot from './Chatbot.jsx';
import NotificationBell from './NotificationBell.jsx';
import AvatarPicker from './AvatarPicker.jsx';
import logo from '../assets/logo.png';
import './DashboardLayout.css';

export default function DashboardLayout() {
  const { user, logout } = useAuth();
  const navigate = useNavigate();
  const [sidebarOpen, setSidebarOpen] = useState(false);
  const [chatOpen, setChatOpen] = useState(false);
  const [avatarPickerOpen, setAvatarPickerOpen] = useState(false);
  const [avatar, setAvatar] = useAvatar();
  const avatarSrc = getAvatarSrc(avatar);

  function handleLogout() {
    logout();
    navigate('/', { replace: true });
  }

  return (
    <div className="dash">
      <aside className={`dash__sidebar ${sidebarOpen ? 'dash__sidebar--open' : ''}`}>
        <div className="dash__brand">
          <img src={logo} alt="" />
          <span>Cureo</span>
        </div>

        <nav className="dash__nav">
          <NavLink to="/dashboard" end className="dash__link">
            Overview
          </NavLink>

          <p className="dash__nav-heading">Run a Prediction</p>
          {DISEASE_LIST.map((disease) => (
            <NavLink key={disease.key} to={`/dashboard/predict/${disease.key}`} className="dash__link">
              <DiseaseIcon icon={disease.icon} className="dash__link-icon" />
              {disease.label}
            </NavLink>
          ))}

          <p className="dash__nav-heading">Reports</p>
          {DISEASE_LIST.map((disease) => (
            <NavLink key={disease.key} to={`/dashboard/reports/${disease.key}`} className="dash__link">
              <DiseaseIcon icon={disease.icon} className="dash__link-icon" />
              {disease.label}
            </NavLink>
          ))}

          <p className="dash__nav-heading">Insights</p>
          <NavLink to="/dashboard/trends" className="dash__link">
            Trends &amp; Calendar
          </NavLink>
        </nav>

        <div className="dash__user">
          <button
            type="button"
            className="dash__user-card"
            onClick={() => setAvatarPickerOpen(true)}
          >
            <span className="dash__avatar">
              {avatarSrc ? <img src={avatarSrc} alt="" /> : <User size={20} className="dash__avatar-fallback" />}
              <span className="dash__avatar-edit">
                <Pencil size={9} />
              </span>
            </span>
            <span className="dash__user-info">
              <strong>{user?.fullName}</strong>
              <span>{user?.email}</span>
            </span>
          </button>
          <button type="button" className="btn btn-secondary btn-block" onClick={handleLogout}>
            Log Out
          </button>
        </div>
      </aside>

      {sidebarOpen && <div className="dash__scrim" onClick={() => setSidebarOpen(false)} />}

      <div className="dash__main">
        <header className="dash__topbar">
          <button
            type="button"
            className="dash__menu-btn"
            onClick={() => setSidebarOpen((open) => !open)}
            aria-label="Toggle menu"
          >
            <Menu size={20} />
          </button>
          <span className="dash__topbar-title">Health Dashboard</span>
          <div className="dash__topbar-spacer" />
          <NotificationBell />
        </header>

        <main className="dash__content">
          <Outlet />
        </main>
      </div>

      {avatarPickerOpen && (
        <AvatarPicker current={avatar} onSelect={setAvatar} onClose={() => setAvatarPickerOpen(false)} />
      )}

      <button
        type="button"
        className="dash__chat-fab"
        onClick={() => setChatOpen(true)}
        aria-label="Open Cureo chatbot"
      >
        <MessageCircle size={24} />
      </button>
      {chatOpen && <Chatbot onClose={() => setChatOpen(false)} />}
    </div>
  );
}
