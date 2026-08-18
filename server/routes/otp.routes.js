const express = require('express');
const otpRouter = express.Router();
const OtpVerification = require('../models/OtpVerification');
const nodemailer = require('nodemailer');

// Email config
const transporter = nodemailer.createTransport({
  service: 'gmail',
  auth: {
    user: process.env.EMAIL,
    pass: process.env.PASSWORD,
  },
});

// Send OTP
otpRouter.post('/api/send-otp', async (req, res) => {
  const { email } = req.body;
  if (!email) return res.status(400).json({ message: 'Email is required' });

  const otp = Math.floor(100000 + Math.random() * 900000).toString();

  try {
    await OtpVerification.findOneAndDelete({ email }); // Clear previous
    await OtpVerification.create({ email, otp });

    await transporter.sendMail({
      from: process.env.EMAIL,
      to: email,
      subject: 'Your OTP Code',
      text: `Your OTP is ${otp}. It is valid for 5 minutes.`,
    });

    res.status(200).json({ message: 'OTP sent successfully' });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Failed to send OTP' });
  }
});

// Verify OTP
otpRouter.post('/api/verify-otp', async (req, res) => {
  const { email, otp } = req.body;
  if (!email || !otp) return res.status(400).json({ message: 'Missing email or OTP' });

  try {
    const record = await OtpVerification.findOne({ email });
    if (!record) return res.status(400).json({ message: 'OTP expired or not found' });

    if (record.otp !== otp) {
      return res.status(400).json({ message: 'Invalid OTP' });
    }

    // Mark rather than delete. /api/reset-password consumes this record as
    // proof that verification happened; deleting it here left that route with
    // nothing to check, which is why it accepted any email outright. The
    // document still expires via the createdAt TTL, so the reset window stays
    // bounded (~5 minutes from send-otp, not from this call — save() does not
    // reset createdAt).
    record.verified = true;
    await record.save();
    res.status(200).json({ message: 'OTP verified successfully' });
  } catch (err) {
    res.status(500).json({ message: 'OTP verification failed' });
  }
});

module.exports = otpRouter;
