import { useCallback, useEffect, useState } from 'react';
import { useAuth } from '../context/AuthContext.jsx';

function storageKey(userId) {
  return `cureo_avatar_${userId}`;
}

export function useAvatar() {
  const { user } = useAuth();
  const [avatar, setAvatarState] = useState(null);

  useEffect(() => {
    if (!user?._id) {
      setAvatarState(null);
      return;
    }
    setAvatarState(localStorage.getItem(storageKey(user._id)));
  }, [user?._id]);

  const setAvatar = useCallback(
    (value) => {
      setAvatarState(value);
      if (user?._id) localStorage.setItem(storageKey(user._id), value);
    },
    [user?._id],
  );

  return [avatar, setAvatar];
}
