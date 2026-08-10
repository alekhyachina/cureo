import { X } from 'lucide-react';
import { AVATARS } from '../data/avatars.js';
import './AvatarPicker.css';

export default function AvatarPicker({ current, onSelect, onClose }) {
  return (
    <div className="avatar-picker-backdrop" onClick={onClose}>
      <div className="avatar-picker" onClick={(e) => e.stopPropagation()}>
        <div className="avatar-picker__header">
          <h2>Choose an avatar</h2>
          <button type="button" onClick={onClose} aria-label="Close">
            <X size={16} />
          </button>
        </div>

        <div className="avatar-picker__grid">
          {AVATARS.map((avatar) => (
            <button
              key={avatar.id}
              type="button"
              className={`avatar-picker__option ${current === avatar.id ? 'avatar-picker__option--selected' : ''}`}
              onClick={() => {
                onSelect(avatar.id);
                onClose();
              }}
            >
              <img src={avatar.src} alt="" />
            </button>
          ))}
        </div>
      </div>
    </div>
  );
}
