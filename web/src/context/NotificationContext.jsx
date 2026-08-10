import { createContext, useContext, useEffect, useState } from 'react';
import { useAuth } from './AuthContext.jsx';

const NotificationContext = createContext(null);

function storageKey(userId) {
  return `cureo_notifications_${userId}`;
}

export function NotificationProvider({ children }) {
  const { user } = useAuth();
  const [notifications, setNotifications] = useState([]);

  // Reload (or clear) notifications whenever the signed-in user changes,
  // same idea as the Flutter app's SharedPreferences-backed NotificationProvider.
  useEffect(() => {
    if (!user?._id) {
      setNotifications([]);
      return;
    }
    try {
      const stored = localStorage.getItem(storageKey(user._id));
      setNotifications(stored ? JSON.parse(stored) : []);
    } catch {
      setNotifications([]);
    }
  }, [user?._id]);

  function persist(next) {
    setNotifications(next);
    if (user?._id) {
      localStorage.setItem(storageKey(user._id), JSON.stringify(next));
    }
  }

  function addNotification(title, description, meta = {}) {
    const entry = {
      id: `${Date.now()}-${Math.random().toString(36).slice(2, 8)}`,
      title,
      description,
      timestamp: new Date().toISOString(),
      isRead: false,
      ...meta,
    };
    persist([entry, ...notifications]);
  }

  function markAllAsRead() {
    if (notifications.every((n) => n.isRead)) return;
    persist(notifications.map((n) => ({ ...n, isRead: true })));
  }

  function clearAll() {
    persist([]);
  }

  function removeNotification(id) {
    persist(notifications.filter((n) => n.id !== id));
  }

  const unreadCount = notifications.filter((n) => !n.isRead).length;

  return (
    <NotificationContext.Provider
      value={{ notifications, unreadCount, addNotification, markAllAsRead, clearAll, removeNotification }}
    >
      {children}
    </NotificationContext.Provider>
  );
}

export function useNotifications() {
  const ctx = useContext(NotificationContext);
  if (!ctx) throw new Error('useNotifications must be used within NotificationProvider');
  return ctx;
}
