const mongoose = require('mongoose');
const cardioDataSchema = new mongoose.Schema({
    userId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    age: {
      type: Number,
      required: true,
      validate: {
        validator: (value) => value >= 0,
        message: 'Age must be non-negative'
      }
    },
    height: {
      type: Number,
      required: true,
      validate: {
        validator: (value) => value > 0,
        message: 'Height must be positive'
      }
    },
    weight: {
      type: Number,
      required: true,
      validate: {
        validator: (value) => value > 0,
        message: 'Weight must be positive'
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
        validator: (value) => value >= 0,
        message: 'Systolic blood pressure must be non-negative'
      }
    },
    ap_lo: {
      type: Number,
      required: true,
      validate: {
        validator: (value) => value >= 0,
        message: 'Diastolic blood pressure must be non-negative'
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
      required: true
    },
    alco: {
      type: Number,
      required: true
    },
    activ: {
      type: Number,
      required: true
    },
    predictionResult: {
      type: String 
    },
    predictedProbability: {
      type: String 
    },
    createdAt: {
      type: Date,
      default: Date.now
    }
})

const CardioData = mongoose.model('CardioData', cardioDataSchema);

module.exports = CardioData;
