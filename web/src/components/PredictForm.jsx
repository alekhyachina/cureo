import './PredictForm.css';

export default function PredictForm({ fields, values, onChange, onSubmit, submitting }) {
  return (
    <form className="predict-form" onSubmit={onSubmit}>
      <div className="predict-form__grid">
        {fields.map((field) => (
          <label key={field.key} className="predict-form__field">
            <span>{field.label}</span>
            {field.type === 'select' ? (
              <select
                required
                value={values[field.key] ?? ''}
                onChange={(e) => onChange(field.key, e.target.value)}
              >
                <option value="" disabled>
                  Select an option
                </option>
                {field.options.map((option) => (
                  <option key={option.value} value={option.value}>
                    {option.label}
                  </option>
                ))}
              </select>
            ) : (
              <input
                type="number"
                step="any"
                required
                min={field.min}
                max={field.max}
                placeholder={field.hint}
                value={values[field.key] ?? ''}
                onChange={(e) => onChange(field.key, e.target.value)}
              />
            )}
          </label>
        ))}
      </div>

      <button type="submit" className="btn btn-primary btn-block" disabled={submitting}>
        {submitting ? 'Submitting…' : 'Submit & Generate Report'}
      </button>
    </form>
  );
}
