const mongoose = require('mongoose');
const lungDataSchema = new mongoose.Schema({
    gender: {
        type: Number,
        required: true,
        enum: [0, 1]
    },
    age: {
        type: Number,
        required: true,
        validate: {
            validator: (value) => value >= 15 && value <= 90,
       message: 'Age must be between 15 and 90'
        }
    },
    smoking: {
        type: Number,
        required: true,
        enum: [1, 2]
    },
    yellow_fingers: {
        type: Number,
        required: true,
        enum: [1, 2]
    },
    anxiety: {
        type: Number,
        required: true,
        enum: [1, 2]
    },
    peer_pressure: {
        type: Number,
        required: true,
        enum: [1, 2]
    },
    chronic_disease: {
        type: Number,
        required: true,
        enum: [1, 2]
    },
    fatigue: {
        type: Number,
        required: true,
        enum: [1, 2]
    },
    allergy: {
        type: Number,
        required: true,
        enum: [1, 2]
    },
    wheezing: {
        type: Number,
        required: true,
        enum: [1, 2]
    },
    alcohol: {
        type: Number,
        required: true,
        enum: [1, 2]
    },
    coughing: {
        type: Number,
        required: true,
        enum: [1, 2]
    },
    shortness_of_breath: {
        type: Number,
        required: true,
        enum: [1, 2]
    },
    swallowing_difficulty: {
        type: Number,
        required: true,
        enum: [1, 2]
    },
    chest_pain: {
        type: Number,
        required: true,
        enum: [1, 2]
    },
    predictionResult: {
        type: String // Store the result of the prediction (e.g., "Lung Cancer" or "No Lung Cancer")
      },
      predictedProbability: {
        type: String // Store the predicted probability (e.g., "85.5%")
      },
    createdAt: {
        type: Date,
        default: Date.now,
    },
});
const LungData = mongoose.model('LungData', lungDataSchema);
module.exports = LungData;