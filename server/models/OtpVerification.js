const mongoose = require('mongoose');

const otpVerificationSchema = new mongoose.Schema({
  email: { type: String, required: true },
  otp: { type: String, required: true },
  // Set by /api/verify-otp and consumed by /api/reset-password. Without it
  // there is no server-side evidence that anyone verified anything, and the
  // reset route has to take the caller's word for it.
  verified: { type: Boolean, default: false },
  createdAt: { type: Date, default: Date.now, expires: 300 }, // expires in 5 mins
});

module.exports = mongoose.model('OtpVerification', otpVerificationSchema);
