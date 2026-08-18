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
        // Excluded from every query by default. Three handlers spread the raw
        // document into their response (`{ token, ...user._doc }`), which was
        // shipping the bcrypt hash to the client on signin, on switch-profile
        // (someone ELSE's hash) and on GET /. A toJSON transform would not have
        // helped — spreading `_doc` bypasses it — so this is enforced at the
        // query layer instead. The two places that genuinely need it,
        // bcrypt.compare in signin and link-existing-user, opt back in with
        // .select('+password').
        select: false,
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