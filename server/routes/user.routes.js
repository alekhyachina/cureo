//Import from packages
const express = require('express');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');

//Import from files
const User = require('../models/user');
const auth = require('../middlewares/authUser');

const authRouter = express.Router();
const { v4: uuidv4 } = require('uuid');

// SIGN UP
authRouter.post('/api/signup', async (req, res) => {
    try {
        const { fullName, email, password, groupId } = req.body;

        const existingUser = await User.findOne({ email });
        if (existingUser) {
            return res.status(400).json({ msg: "User with same email already exists!" });
        }

        // Optional: validate groupId if provided
        if (groupId) {
            const groupExists = await User.findOne({ groupId });
            if (!groupExists) {
                return res.status(400).json({ msg: "Invalid groupId provided." });
            }
        }

        const hashedPassword = await bcrypt.hash(password, 10);

        let user = new User({
            fullName,
            email,
            password: hashedPassword,
            groupId: groupId || uuidv4(), // use existing or generate new
        });

        user = await user.save();
        res.status(200).json({ message: 'Account created successfully!', data: user });

    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// SIGN IN
authRouter.post('/api/signin', async (req, res) => {
    try {
        const { email, password } = req.body;

        const user = await User.findOne({ email });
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
        res.json({ token, ...user._doc });
    } catch (e) {
        res.status(500).json({ error: e.message });
    }
});

// RESET PASSWORD
authRouter.post('/api/reset-password', async (req, res) => {
  try {
    const { email, newPassword } = req.body;

    if (!email || !newPassword) {
      return res.status(400).json({ msg: 'Email and new password are required' });
    }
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

        const parentuserid = req.user;
      

        const existingUser = await User.findOne({ email });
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

        res.status(200).json({ message: "User linked to group successfully.", data: existingUser });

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

        if (!targetUser) return res.status(404).json({ msg: "User not found." });
        if (currentUser.groupId !== targetUser.groupId)
            return res.status(403).json({ msg: "Not allowed to switch to this user." });

        const token = jwt.sign({ id: targetUser._id }, process.env.JWT_SECRET);
        res.status(200).json({ token, ...targetUser._doc });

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
    const user = await User.findById(req.user);
    res.json({ ...user._doc, token: req.token });
});


module.exports = authRouter;

