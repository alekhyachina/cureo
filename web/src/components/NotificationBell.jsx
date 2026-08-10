import { useEffect, useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { Bell } from 'lucide-react';
import { useNotifications } from '../context/NotificationContext.jsx';
import { timeAgo } from '../utils/timeAgo.js';
import './NotificationBell.css';

export default function NotificationBell() {
  const { notifications, unreadCount, markAllAsRead, clearAll } = useNotifications();
  const [open, setOpen] = useState(false);
  const navigate = useNavigate();
  const panelRef = useRef(null);

  useEffect(() => {
    function handleClickOutside(e) {
      if (panelRef.current && !panelRef.current.contains(e.target)) {
        setOpen(false);
      }
    }
    if (open) document.addEventListener('mousedown', handleClickOutside);
    return () => document.removeEventListener('mousedown', handleClickOutside);
  }, [open]);

  function togglePanel() {
    setOpen((prev) => {
      const next = !prev;
      if (next) markAllAsRead();
      return next;
    });
  }

  function handleItemClick(notification) {
    setOpen(false);
    if (notification.disease) {
      navigate(`/dashboard/reports/${notification.disease}`);
    }
  }

  return (
    <div className="notif-bell" ref={panelRef}>
      <button type="button" className="notif-bell__trigger" onClick={togglePanel} aria-label="Notifications">
        <Bell size={18} />
        {unreadCount > 0 && <span className="notif-bell__badge">{unreadCount}</span>}
      </button>

      {open && (
        <div className="notif-panel">
          <div className="notif-panel__header">
            <span>Notifications</span>
            {notifications.length > 0 && (
              <button type="button" onClick={clearAll}>
                Clear all
              </button>
            )}
          </div>

          <div className="notif-panel__list">
            {notifications.length === 0 ? (
              <p className="notif-panel__empty">No notifications yet.</p>
            ) : (
              notifications.map((notification) => (
                <button
                  key={notification.id}
                  type="button"
                  className="notif-panel__item"
                  onClick={() => handleItemClick(notification)}
                >
                  <strong>{notification.title}</strong>
                  <span>{notification.description}</span>
                  <em>{timeAgo(notification.timestamp)}</em>
                </button>
              ))
            )}
          </div>
        </div>
      )}
    </div>
  );
}
