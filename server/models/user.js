const mongoose = require('mongoose');
const { v4: uuidv4 } = require('uuid');
const userSchema = mongoose.Schema({
    fullName: {
        type: String,
        required: true,
        trim: true,
    },
    email: {
        type: String,
        required: true,
        unique: true,
        trim: true,
        validate: {
            validator: (value) => {
                const re = /^[\w-.]+@([\w-]+.)+[\w-]{2,4}$/;
                return value.match(re);
            },
            message: "Please enter a valid email address",
        },
    },
    password: {
        type: String,
        required: true,
    },
    groupId: {
    type: String,
    default: uuidv4 // auto generates unique group ID
    },
    userCardioPredictionData: [{ type: mongoose.Schema.Types.ObjectId, ref: 'CardioData'}],
    userDiaPredictionData: [{ type: mongoose.Schema.Types.ObjectId, ref: 'DiaData'}],
    userLungPredictionData: [{ type: mongoose.Schema.Types.ObjectId, ref: 'LungData'}],
});


const User = mongoose.model('User',userSchema);
module.exports = User;