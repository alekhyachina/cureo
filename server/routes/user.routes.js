//Import from packages
const express = require('express');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');

//Import from files
const User = require('../models/user');
const OtpVerification = require('../models/OtpVerification');
const auth = require('../middlewares/authUser');

const authRouter = express.Router();
const { v4: uuidv4 } = require('uuid');

// These handlers pass request-body values straight into Mongoose filters.
// Mongoose does not strip `$`-prefixed keys by default, so a body of
// {"email": {"$gt": ""}} became a query operator that matched an arbitrary
// user — a full account takeover on /api/reset-password without knowing any
// email address. Reject anything that is not a non-empty plain string.
// Note this also covers the array form ({"email": ["a","b"]} casts to $in),
// which mongoose's own sanitizeFilter does NOT catch.
function invalidStrings(...values) {
  return values.some((v) => typeof v !== 'string' || v.trim() === '');
}

const MIN_PASSWORD_LENGTH = 8;

// SIGN UP
authRouter.post('/api/signup', async (req, res) => {
    try {
        // groupId is deliberately NOT read from the body any more. It used to
        // be accepted from the client and only checked for existence — which
        // is not authorization. Anyone who learned a groupId (it was returned
        // in every signin response) could sign up into that family group, and
        // /api/switch-profile then mints a full token for any member of your
        // own group with no password. Joining a group now goes exclusively
        // through /api/link-existing-user, which verifies a password first.
        const { fullName, email, password } = req.body;

        if (invalidStrings(fullName, email, password)) {
            return res.status(400).json({ msg: 'Invalid request body' });
        }
        if (password.length < MIN_PASSWORD_LENGTH) {
            return res.status(400).json({ msg: `Password must be at least ${MIN_PASSWORD_LENGTH} characters` });
        }

        const existingUser = await User.findOne({ email });
        if (existingUser) {
            return res.status(400).json({ msg: "User with same email already exists!" });
        }

        const hashedPassword = await bcrypt.hash(password, 10);

        let user = new User({
            fullName,
            email,
            password: hashedPassword,
            groupId: uuidv4(),
        });

        user = await user.save();
        // Projected: the previous `data: user` shipped the bcrypt hash and the
        // groupId. Neither client reads this body.
        res.status(200).json({
            message: 'Account created successfully!',
            data: { _id: user._id, fullName: user.fullName, email: user.email },
        });

    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// SIGN IN
authRouter.post('/api/signin', async (req, res) => {
    try {
        const { email, password } = req.body;

        if (invalidStrings(email, password)) {
            return res.status(400).json({ msg: 'Invalid request body' });
        }

        // .select('+password') because the schema now excludes it by default.
        const user = await User.findOne({ email }).select('+password');
        if (!user) {
            return res.status(400).json({
                msg: "User with this email does not exist!"
            });
        }
        const isMatch = await bcrypt.compare(password, user.password);
        if (!isMatch) {
            return res.status(400).json({ msg: "Incorrect Password." });
        }
        const token = jwt.sign({ id: user._id }, process.env.JWT_SECRET);
        // Explicit field list rather than `...user._doc`: the spread returned
        // the bcrypt hash and the groupId to the client on every login.
        res.json({
            token,
            _id: user._id,
            fullName: user.fullName,
            email: user.email,
            userCardioPredictionData: user.userCardioPredictionData,
            userDiaPredictionData: user.userDiaPredictionData,
            userLungPredictionData: user.userLungPredictionData,
        });
    } catch (e) {
        res.status(500).json({ error: e.message });
    }
});

// RESET PASSWORD
authRouter.post('/api/reset-password', async (req, res) => {
  try {
    const { email, newPassword } = req.body;

    if (invalidStrings(email, newPassword)) {
      return res.status(400).json({ msg: 'Email and new password are required' });
    }
    // Length checked before the OTP lookup so the 400 is deterministic.
    if (newPassword.length < MIN_PASSWORD_LENGTH) {
      return res.status(400).json({ msg: `Password must be at least ${MIN_PASSWORD_LENGTH} characters` });
    }

    // This route previously rewrote any account's password given only an email
    // address — no auth, no token, no OTP. The OTP flow existed but was purely
    // decorative: /api/verify-otp deleted its record and returned a message,
    // leaving nothing server-side to prove verification had happened.
    // The record now survives verification with `verified: true` and is
    // consumed here, so the reset is single-use and bounded by the OTP's own
    // 5-minute TTL. Deliberately NOT redesigned as "verify-otp returns a reset
    // token": that would change the request shape and break the Flutter app,
    // which already calls verify-otp then reset-password with the same email.
    const otpRecord = await OtpVerification.findOne({ email, verified: true });
    if (!otpRecord) {
      return res.status(400).json({ msg: 'Please verify the OTP sent to your email before resetting the password' });
    }
    await OtpVerification.deleteOne({ _id: otpRecord._id });

    const user = await User.findOne({ email });
    if (!user) {
      return res.status(400).json({ msg: 'No user found with this email' });
    }
    const hashedPassword = await bcrypt.hash(newPassword, 10);
    user.password = hashedPassword;
    await user.save();

    res.status(200).json({ message: 'Password has been reset successfully' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

authRouter.post('/api/create-profile-in-group',auth, async (req, res) => {
    try {
        const { fullName, email, password } = req.body;

        const parentuserid = req.user;
       

        const existingUser = await User.findOne({ email });
        if (existingUser) {
            return res.status(400).json({ msg: "User with this email already exists!" });
        }

        const parentUser = await User.findById(parentuserid);

        if (!parentUser) return res.status(404).json({ msg: "Parent user not found." });

        const hashedPassword = await bcrypt.hash(password, 10);

        let newUser = new User({
            fullName,
            email,
            password: hashedPassword,
            groupId: parentUser.groupId,
        });

        newUser = await newUser.save();
        res.status(200).json({ message: 'Profile created in group!', data: newUser });

    } catch (e) {
        res.status(500).json({ error: e.message });
    }
});

authRouter.post('/api/link-existing-user',auth, async (req, res) => {
    try {
        const { email, password } = req.body;

        if (invalidStrings(email, password)) {
            return res.status(400).json({ msg: 'Invalid request body' });
        }

        const parentuserid = req.user;

        // .select('+password') for the bcrypt.compare below; the schema now
        // excludes it. This lookup was also an arbitrary-user-selection oracle
        // for any authenticated caller before the type guard above.
        const existingUser = await User.findOne({ email }).select('+password');
        if (!existingUser) return res.status(404).json({ msg: "User not found." });

        const isMatch = await bcrypt.compare(password, existingUser.password);
        if (!isMatch) return res.status(400).json({ msg: "Incorrect Password." });

        const parentUser = await User.findById(parentuserid);

        if (!parentUser) return res.status(404).json({ msg: "Parent user not found." });

         // Don't relink if already linked
        if (existingUser.groupId === parentUser.groupId) {
            return res.status(400).json({ msg: "User already in group" });
        }

        // Limit group size
        const groupCount = await User.countDocuments({ groupId: parentUser.groupId });
        if (groupCount >= 5) {
            return res.status(400).json({ msg: "Group limit reached (5 users)" });
        }

        existingUser.groupId = parentUser.groupId;
        await existingUser.save();

        // Projected — `data: existingUser` returned the linked user's bcrypt
        // hash to the caller.
        res.status(200).json({
            message: "User linked to group successfully.",
            data: { _id: existingUser._id, fullName: existingUser.fullName, email: existingUser.email },
        });

    } catch (e) {
        res.status(500).json({ error: e.message });
    }
});



authRouter.post('/api/switch-profile',auth, async (req, res) => {
    try {
        const { targetUserId } = req.body;

        const currentuserid = req.user; 

        const currentUser = await User.findById(currentuserid);
        const targetUser = await User.findById(targetUserId);

        if (!currentUser) return res.status(404).json({ msg: "User not found." });
        if (!targetUser) return res.status(404).json({ msg: "User not found." });
        if (currentUser.groupId !== targetUser.groupId)
            return res.status(403).json({ msg: "Not allowed to switch to this user." });

        const token = jwt.sign({ id: targetUser._id }, process.env.JWT_SECRET);
        // Projected — the spread returned ANOTHER user's bcrypt hash to the
        // caller, which is the worst of the three leak sites.
        res.status(200).json({
            token,
            _id: targetUser._id,
            fullName: targetUser.fullName,
            email: targetUser.email,
            userCardioPredictionData: targetUser.userCardioPredictionData,
            userDiaPredictionData: targetUser.userDiaPredictionData,
            userLungPredictionData: targetUser.userLungPredictionData,
        });

    } catch (e) {
        res.status(500).json({ error: e.message });
    }
});

authRouter.post('/api/unlink-user',auth, async (req, res) => {
    try {
        const { targetUserId } = req.body;

        const currentuserid = req.user; 
        
        const currentUser = await User.findById(currentuserid);
        const targetUser = await User.findById(targetUserId);
        if (!targetUser) return res.status(404).json({ msg: "User not found" });

        if (targetUser.groupId !== currentUser.groupId) {
            return res.status(403).json({ msg: "User not in your group" });
        }

        const { v4: uuidv4 } = require('uuid');
        targetUser.groupId = uuidv4();
        await targetUser.save();

        res.status(200).json({ msg: "User removed from group successfully" });

    } catch (e) {
        res.status(500).json({ error: e.message });
    }
});

//token is valid
authRouter.post('/tokenIsValid', async (req, res) => {
    try {
        const token = req.header('x-auth-token');
        if (!token) return res.json(false);
        const verified = jwt.verify(token, process.env.JWT_SECRET);
        if (!verified) return res.json(false);

        const user = await User.findById(verified.id);
        if (!user) return res.json(false);
        res.json(true);
    } catch (e) {
        res.status(500).json({ error: e.message });
    }
});

authRouter.get('/api/group-members',auth, async (req, res) => {
    try {
        const currentuserid = req.user;

        const currentUser = await User.findById(currentuserid);
        if (!currentUser) return res.status(404).json({ msg: "User not found." });

        const groupUsers = await User.find(
            { groupId: currentUser.groupId },
            '_id email fullName'
        );

        res.status(200).json(groupUsers);
    } catch (e) {
        res.status(500).json({ error: e.message });
    }
});


// get user data by token
authRouter.get('/', auth, async (req, res) => {
    // This was the only async handler in the file with no try/catch and no
    // null check. Express 4 does not catch rejected promises from async
    // handlers, and Node defaults to --unhandled-rejections=throw, so a
    // transient Mongo error — or a token belonging to a since-deleted user,
    // which made `user._doc` a TypeError — terminated the whole API process.
    // Both clients call this endpoint on every startup.
    try {
        const user = await User.findById(req.user);
        if (!user) {
            return res.status(404).json({ msg: 'User not found.' });
        }
        // Explicit fields rather than `...user._doc`, which shipped the bcrypt
        // hash and groupId on every page load.
        res.json({
            _id: user._id,
            fullName: user.fullName,
            email: user.email,
            userCardioPredictionData: user.userCardioPredictionData,
            userDiaPredictionData: user.userDiaPredictionData,
            userLungPredictionData: user.userLungPredictionData,
            token: req.token,
        });
    } catch (e) {
        console.error('GET / failed:', e);
        res.status(500).json({ error: 'Could not load user profile.' });
    }
});


module.exports = authRouter;

