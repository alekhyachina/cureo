const mongoose = require('mongoose');
const diaDataSchema = new mongoose.Schema({
    userId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
        age: {
            type: Number,
            required: true,
            validate: {
                validator: (value) => value >= 20 && value <= 65,
           message: 'Age must be between 20 and 65'
            }
        },
        gender: {
            type: Number,
            required: true,
            enum: [0, 1]
        },
        polyuria: {
            type: Number,
            required: true,
            enum: [0, 1]
        },
        polydipsia: {
            type: Number,
            required: true,
            enum: [0, 1] 
        },
        sudden_weight_loss: {
            type: Number,
            required: true,
            enum: [0, 1] 
        },
        weakness: {
            type: Number,
            required: true,
            enum: [0, 1]
        },
        polyphagia: {
            type: Number,
            required: true,
            enum: [0, 1]
        },
        genital_thrush: {
            type: Number,
            required: true,
            enum: [0, 1]
        },
        visual_blurring: {
            type: Number,
            required: true,
            enum: [0, 1] 
        },
        itching: {
            type: Number,
            required: true,
            enum: [0, 1] 
        },
        irritability: {
            type: Number,
            required: true,
            enum: [0, 1] 
        },
        delayed_healing: {
            type: Number,
            required: true,
            enum: [0, 1]
        },
        partial_paresis: {
            type: Number,
            required: true,
            enum: [0, 1]
        },
        muscle_stiffness: {
            type: Number,
            required: true,
            enum: [0, 1]
        },
        alopecia: {
            type: Number,
            required: true,
            enum: [0, 1] 
        },
        obesity: {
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
        createdAt: {
          type: Date,
          default: Date.now
        }
    })
    const DiaData = mongoose.model('DiaData', diaDataSchema);

    module.exports = DiaData;