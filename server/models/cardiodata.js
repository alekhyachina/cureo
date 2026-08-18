const mongoose = require('mongoose');

// Bounds are deliberately wide: they exist to catch typos and unit mistakes
// (a height entered in metres, a transposed blood-pressure pair), not to
// restrict who may use the app. Values that are clinically plausible but
// outside the model's training population are allowed through and reported
// separately as warnings by mlmodels/cardiovascular/scripts/predict.py.
const cardioDataSchema = new mongoose.Schema({
    userId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    age: {
      type: Number,
      required: true,
      validate: {
        validator: (value) => Number.isFinite(value) && value >= 1 && value <= 120,
        message: 'Age must be between 1 and 120 years'
      }
    },
    height: {
      type: Number,
      required: true,
      // Centimetres. The model's scaler was fitted on cm (mean 164.44), and
      // the lower bound of 100 is what rejects a height typed in metres.
      validate: {
        validator: (value) => Number.isFinite(value) && value >= 100 && value <= 250,
        message: 'Height must be between 100 and 250 cm (enter centimetres, not metres)'
      }
    },
    weight: {
      type: Number,
      required: true,
      validate: {
        validator: (value) => Number.isFinite(value) && value >= 20 && value <= 300,
        message: 'Weight must be between 20 and 300 kg'
      }
    },
    gender: {
      type: Number,
      required: true,
      enum : [1 , 2]
    },
    ap_hi: {
      type: Number,
      required: true,
      validate: {
        validator: (value) => Number.isFinite(value) && value >= 50 && value <= 300,
        message: 'Systolic blood pressure must be between 50 and 300 mm Hg'
      }
    },
    ap_lo: {
      type: Number,
      required: true,
      // Lower bound is non-zero: predict.py divides by this value.
      validate: {
        validator: (value) => Number.isFinite(value) && value >= 30 && value <= 200,
        message: 'Diastolic blood pressure must be between 30 and 200 mm Hg'
      }
    },
    cholesterol: {
      type: Number,
      required: true,
      enum: [1, 2, 3]
    },
    gluc: {
      type: Number,
      required: true,
      enum: [1, 2, 3]
    },
    smoke: {
      type: Number,
      required: true,
      enum: [0, 1]
    },
    alco: {
      type: Number,
      required: true,
      enum: [0, 1]
    },
    activ: {
      type: Number,
      required: true,
      enum: [0, 1]
    },
    predictionResult: {
      type: String
    },
    predictedProbability: {
      type: String
    },
    // Populated by the worker from predict.py when the submitted values sit
    // outside the model's training distribution.
    warnings: {
      type: [String],
      default: []
    },
    createdAt: {
      type: Date,
      default: Date.now
    }
})

// Cross-field check: systolic pressure is by definition the higher of the
// two. Individually 80 and 120 are both valid, so this can only be caught by
// comparing them. Runs on save(); findByIdAndUpdate() does not trigger it
// without runValidators, which is what the worker's result write relies on.
cardioDataSchema.pre('validate', function (next) {
  if (
    Number.isFinite(this.ap_hi) &&
    Number.isFinite(this.ap_lo) &&
    this.ap_hi <= this.ap_lo
  ) {
    this.invalidate(
      'ap_hi',
      'Systolic pressure must be higher than diastolic — the two values look swapped'
    );
  }
  next();
});

const CardioData = mongoose.model('CardioData', cardioDataSchema);

module.exports = CardioData;
