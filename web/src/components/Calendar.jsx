import { useState } from 'react';
import { ChevronLeft, ChevronRight } from 'lucide-react';
import './Calendar.css';

const WEEKDAYS = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

export function toDateKey(date) {
  const year = date.getFullYear();
  const month = String(date.getMonth() + 1).padStart(2, '0');
  const day = String(date.getDate()).padStart(2, '0');
  return `${year}-${month}-${day}`;
}

function buildMonthCells(year, month) {
  const firstWeekday = new Date(year, month, 1).getDay();
  const daysInMonth = new Date(year, month + 1, 0).getDate();
  const cells = Array(firstWeekday).fill(null);
  for (let day = 1; day <= daysInMonth; day += 1) {
    cells.push(new Date(year, month, day));
  }
  return cells;
}

export default function Calendar({ markedDates, selectedDate, onSelectDate }) {
  const today = new Date();
  const [viewDate, setViewDate] = useState(new Date(today.getFullYear(), today.getMonth(), 1));

  const cells = buildMonthCells(viewDate.getFullYear(), viewDate.getMonth());
  const monthLabel = viewDate.toLocaleDateString(undefined, { month: 'long', year: 'numeric' });

  function changeMonth(delta) {
    setViewDate((prev) => new Date(prev.getFullYear(), prev.getMonth() + delta, 1));
  }

  return (
    <div className="calendar">
      <div className="calendar__header">
        <button type="button" onClick={() => changeMonth(-1)} aria-label="Previous month">
          <ChevronLeft size={16} />
        </button>
        <strong>{monthLabel}</strong>
        <button type="button" onClick={() => changeMonth(1)} aria-label="Next month">
          <ChevronRight size={16} />
        </button>
      </div>

      <div className="calendar__weekdays">
        {WEEKDAYS.map((label, index) => (
          <span key={index}>{label}</span>
        ))}
      </div>

      <div className="calendar__grid">
        {cells.map((date, index) => {
          if (!date) return <span key={`empty-${index}`} className="calendar__cell calendar__cell--empty" />;

          const key = toDateKey(date);
          const hasReports = markedDates.has(key);
          const isSelected = key === selectedDate;
          const isToday = key === toDateKey(today);

          return (
            <button
              key={key}
              type="button"
              className={[
                'calendar__cell',
                hasReports && 'calendar__cell--marked',
                isSelected && 'calendar__cell--selected',
                isToday && 'calendar__cell--today',
              ]
                .filter(Boolean)
                .join(' ')}
              disabled={!hasReports}
              onClick={() => onSelectDate(isSelected ? null : key)}
            >
              {date.getDate()}
            </button>
          );
        })}
      </div>

      <p className="calendar__hint">Highlighted days have at least one report — click to view.</p>
    </div>
  );
}
