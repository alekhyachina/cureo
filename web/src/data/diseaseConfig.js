// Field schemas mirror the Mongoose models in server/models/*.js exactly
// (same keys, same enum values) so submissions pass backend validation.
// Endpoint paths mirror server/routes/*.routes.js and server/routes/py.routes.js.

const YES_NO_1_0 = [
  { value: '1', label: 'Yes' },
  { value: '0', label: 'No' },
];

const YES_NO_1_2 = [
  { value: '1', label: 'Yes' },
  { value: '2', label: 'No' },
];

export const DISEASES = {
  cardio: {
    key: 'cardio',
    label: 'Heart Attack',
    shortLabel: 'Cardio',
    icon: 'heart',
    threshold: 44,
    dataKey: 'cardiodata',
    listKey: 'cardioDataList',
    endpoints: {
      submit: '/api/cardiodata',
      predict: '/cardio-predict',
      latestCard: '/view-cardio-card',
      list: '/cardio-report-list',
      report: '/view-cardio-report',
      deleteBase: '/delete-cardio-report',
    },
    fields: [
      { key: 'age', label: 'Age', type: 'number', hint: 'in years', min: 1, max: 120 },
      // Centimetres, not metres: the model's scaler was fitted on cm
      // (mean 164.44). See mlmodels/cardiovascular/scripts/predict.py.
      { key: 'height', label: 'Height', type: 'number', hint: 'in cm (e.g. 170)', min: 100, max: 250 },
      { key: 'weight', label: 'Weight', type: 'number', hint: 'in kg', min: 20, max: 300 },
      {
        key: 'gender',
        label: 'Gender',
        type: 'select',
        options: [
          { value: '1', label: 'Male' },
          { value: '2', label: 'Female' },
        ],
      },
      { key: 'ap_hi', label: 'Systolic Pressure', type: 'number', hint: 'in mm of Hg (the higher number)', min: 50, max: 300 },
      { key: 'ap_lo', label: 'Diastolic Pressure', type: 'number', hint: 'in mm of Hg (the lower number)', min: 30, max: 200 },
      {
        key: 'cholesterol',
        label: 'Blood Cholesterol Level',
        type: 'select',
        options: [
          { value: '1', label: 'Normal' },
          { value: '2', label: 'High' },
          { value: '3', label: 'Above' },
        ],
      },
      {
        key: 'gluc',
        label: 'Blood Sugar (Glucose) Level',
        type: 'select',
        options: [
          { value: '1', label: 'Normal' },
          { value: '2', label: 'High' },
          { value: '3', label: 'Above' },
        ],
      },
      { key: 'smoke', label: 'Do you smoke?', type: 'select', options: YES_NO_1_0 },
      { key: 'alco', label: 'Do you consume alcohol?', type: 'select', options: YES_NO_1_0 },
      { key: 'activ', label: 'Do you exercise regularly?', type: 'select', options: YES_NO_1_0 },
    ],
    // Checked on submit. min/max cannot express this: 80 and 120 are each
    // individually valid, but systolic below diastolic means they were
    // entered the wrong way round. Mirrors the pre('validate') hook in
    // server/models/cardiodata.js.
    validate: (values) => {
      const hi = Number(values.ap_hi);
      const lo = Number(values.ap_lo);
      if (Number.isFinite(hi) && Number.isFinite(lo) && hi <= lo) {
        return 'Systolic pressure must be higher than diastolic — those two values look swapped.';
      }
      return null;
    },
  },

  diabetes: {
    key: 'diabetes',
    label: 'Diabetes',
    shortLabel: 'Diabetes',
    icon: 'blood',
    threshold: 65,
    dataKey: 'diadata',
    listKey: 'diaDataList',
    endpoints: {
      submit: '/api/diadata',
      predict: '/dia-predict',
      latestCard: '/view-dia-card',
      list: '/dia-report-list',
      report: '/view-dia-report',
      deleteBase: '/delete-dia-report',
    },
    fields: [
      { key: 'age', label: 'Age', type: 'number', hint: 'in years (20-65)', min: 20, max: 65 },
      {
        key: 'gender',
        label: 'Gender',
        type: 'select',
        options: [
          { value: '0', label: 'Male' },
          { value: '1', label: 'Female' },
        ],
      },
      { key: 'polyuria', label: 'Do you urinate frequently?', type: 'select', options: YES_NO_1_0 },
      { key: 'polydipsia', label: 'Do you suffer from excessive thirst?', type: 'select', options: YES_NO_1_0 },
      { key: 'sudden_weight_loss', label: 'Are you facing irregular weight loss?', type: 'select', options: YES_NO_1_0 },
      { key: 'weakness', label: 'Do you feel weak?', type: 'select', options: YES_NO_1_0 },
      { key: 'polyphagia', label: 'Do you suffer from excessive hunger?', type: 'select', options: YES_NO_1_0 },
      { key: 'genital_thrush', label: 'Does your genitals have itching or redness?', type: 'select', options: YES_NO_1_0 },
      { key: 'visual_blurring', label: 'Do your eyes feel blurry?', type: 'select', options: YES_NO_1_0 },
      { key: 'itching', label: 'Do you feel itching?', type: 'select', options: YES_NO_1_0 },
      { key: 'irritability', label: 'Do you feel easily upset or annoyed?', type: 'select', options: YES_NO_1_0 },
      { key: 'delayed_healing', label: 'Do your cuts or wounds take long to heal?', type: 'select', options: YES_NO_1_0 },
      { key: 'partial_paresis', label: 'Do you feel weak in part of your body?', type: 'select', options: YES_NO_1_0 },
      { key: 'muscle_stiffness', label: 'Do your muscles feel tight or hard?', type: 'select', options: YES_NO_1_0 },
      { key: 'alopecia', label: 'Are you losing hair?', type: 'select', options: YES_NO_1_0 },
      { key: 'obesity', label: 'Are you very overweight?', type: 'select', options: YES_NO_1_0 },
    ],
  },

  lung: {
    key: 'lung',
    label: 'Lung Cancer',
    shortLabel: 'Lung',
    icon: 'lungs',
    threshold: 51.5,
    dataKey: 'lungdata',
    listKey: 'lungDataList',
    endpoints: {
      submit: '/api/lungdata',
      predict: '/lung-predict',
      latestCard: '/view-lung-card',
      list: '/lung-report-list',
      report: '/view-lung-report',
      deleteBase: '/delete-lung-report',
    },
    fields: [
      {
        key: 'gender',
        label: 'Gender',
        type: 'select',
        options: [
          { value: '0', label: 'Male' },
          { value: '1', label: 'Female' },
        ],
      },
      { key: 'age', label: 'Age', type: 'number', hint: 'in years (15-90)', min: 15, max: 90 },
      { key: 'smoking', label: 'Do you smoke?', type: 'select', options: YES_NO_1_2 },
      { key: 'yellow_fingers', label: 'Do you have yellow fingers?', type: 'select', options: YES_NO_1_2 },
      { key: 'anxiety', label: 'Do you suffer from anxiety?', type: 'select', options: YES_NO_1_2 },
      { key: 'peer_pressure', label: 'Do you suffer from peer pressure?', type: 'select', options: YES_NO_1_2 },
      { key: 'chronic_disease', label: 'Do you have any chronic diseases?', type: 'select', options: YES_NO_1_2 },
      { key: 'fatigue', label: 'Are you suffering from fatigue?', type: 'select', options: YES_NO_1_2 },
      { key: 'allergy', label: 'Do you have allergies?', type: 'select', options: YES_NO_1_2 },
      { key: 'wheezing', label: 'Do you have wheezing?', type: 'select', options: YES_NO_1_2 },
      { key: 'alcohol', label: 'Do you drink alcohol?', type: 'select', options: YES_NO_1_2 },
      { key: 'coughing', label: 'Do you have coughing?', type: 'select', options: YES_NO_1_2 },
      { key: 'shortness_of_breath', label: 'Do you have shortness of breath?', type: 'select', options: YES_NO_1_2 },
      { key: 'swallowing_difficulty', label: 'Do you have difficulty swallowing?', type: 'select', options: YES_NO_1_2 },
      { key: 'chest_pain', label: 'Do you suffer from chest pain?', type: 'select', options: YES_NO_1_2 },
    ],
  },
};

export const DISEASE_LIST = Object.values(DISEASES);

// Same tone logic as the Flutter prediction cards: "no ... risk" -> safe,
// "low"/"medium" -> caution, anything else classed as a positive risk result.
export function getRiskTone(resultLabel) {
  if (!resultLabel) return 'unknown';
  const value = resultLabel.toLowerCase();
  if (value.includes('no ')) return 'safe';
  if (value.includes('low') || value.includes('medium')) return 'caution';
  return 'danger';
}

export function parseProbability(probabilityLabel) {
  if (!probabilityLabel) return 0;
  const parsed = parseFloat(String(probabilityLabel).replace('%', ''));
  return Number.isNaN(parsed) ? 0 : parsed;
}
