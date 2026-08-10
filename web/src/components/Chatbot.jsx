import { useState, useRef, useEffect } from 'react';
import { X, Send } from 'lucide-react';
import './Chatbot.css';

// Placeholder only — the real assistant (server/routes/cardiodata.routes.js
// POST /chatbot-health) streams from a local Ollama model and injects the
// user's latest prediction data. That integration is intentionally skipped
// for now; this returns fixed canned tips so the dashboard has a working
// chat UI to wire the real thing into later.
const CANNED_REPLIES = [
  {
    match: /heart|cardio|blood pressure|cholesterol/i,
    reply:
      'For heart health: keep an eye on blood pressure, cut back on salty/fried food, and aim for 30 minutes of walking most days. Not medical advice.',
  },
  {
    match: /diabetes|sugar|glucose/i,
    reply:
      'For diabetes risk: watch added sugar, stay active after meals, and get regular blood sugar checks if you have symptoms. Not medical advice.',
  },
  {
    match: /lung|smoking|cough|breath/i,
    reply:
      'For lung health: avoiding smoking (and secondhand smoke) is the single biggest factor. If coughing or breathlessness persists, get it checked. Not medical advice.',
  },
  {
    match: /hi|hello|hey/i,
    reply: "Hi! I'm Cureo's health assistant. Ask me about heart, diabetes, or lung health tips.",
  },
  {
    match: /report|prediction|result/i,
    reply:
      'You can view all your past reports under Reports in the sidebar, and see trends over time under Trends & Calendar.',
  },
];

const FALLBACK_REPLY =
  "I'm a placeholder assistant for now — try asking about heart, diabetes, or lung health. Not medical advice.";

function getCannedReply(message) {
  const found = CANNED_REPLIES.find((entry) => entry.match.test(message));
  return found ? found.reply : FALLBACK_REPLY;
}

export default function Chatbot({ onClose }) {
  const [messages, setMessages] = useState([
    {
      role: 'bot',
      text: "Hi, I'm the Cureo health assistant (demo mode — not connected to the live AI yet). Ask me anything about heart, diabetes, or lung health.",
    },
  ]);
  const [input, setInput] = useState('');
  const [typing, setTyping] = useState(false);
  const listRef = useRef(null);

  useEffect(() => {
    listRef.current?.scrollTo({ top: listRef.current.scrollHeight });
  }, [messages, typing]);

  function handleSend(e) {
    e.preventDefault();
    const text = input.trim();
    if (!text) return;

    setMessages((prev) => [...prev, { role: 'user', text }]);
    setInput('');
    setTyping(true);

    // Simulated latency so it reads like a real reply, not an instant lookup.
    setTimeout(() => {
      setMessages((prev) => [...prev, { role: 'bot', text: getCannedReply(text) }]);
      setTyping(false);
    }, 600);
  }

  return (
    <div className="chatbot">
      <div className="chatbot__header">
        <span>Cureo Chatbot</span>
        <button type="button" onClick={onClose} aria-label="Close chat">
          <X size={16} />
        </button>
      </div>

      <div className="chatbot__messages" ref={listRef}>
        {messages.map((msg, index) => (
          <div key={index} className={`chatbot__bubble chatbot__bubble--${msg.role}`}>
            {msg.text}
          </div>
        ))}
        {typing && <div className="chatbot__bubble chatbot__bubble--bot chatbot__bubble--typing">Typing…</div>}
      </div>

      <form className="chatbot__input" onSubmit={handleSend}>
        <input
          type="text"
          placeholder="Type your message…"
          value={input}
          onChange={(e) => setInput(e.target.value)}
        />
        <button type="submit" aria-label="Send message">
          <Send size={15} />
        </button>
      </form>
    </div>
  );
}
