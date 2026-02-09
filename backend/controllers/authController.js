const jwt = require('jsonwebtoken');
const User = require('../models/User');
const Payment = require('../models/Payment');
const sendEmail = require('../utils/sendEmail');
const crypto = require('crypto');


// @desc    Forgot password - Send 6-digit code
// @route   POST /api/auth/forgot-password
// @access  Public
const forgotPassword = async (req, res, next) => {
    try {
        const { email } = req.body;
        const user = await User.findOne({ email });

        if (!user) {
            res.status(404);
            throw new Error('User not found with that email');
        }

        // Generate 6-digit code
        const resetCode = Math.floor(100000 + Math.random() * 900000).toString();

        // Save to DB
        user.resetPasswordCode = resetCode;
        user.resetPasswordExpire = Date.now() + 10 * 60 * 1000; // 10 minutes
        await user.save();

        const message = `Your password reset code is: ${resetCode}. It will expire in 10 minutes.`;

        try {
            await sendEmail({
                email: user.email,
                subject: 'Password Reset Code',
                message
            });

            res.status(200).json({ success: true, message: 'Email sent' });
        } catch (error) {
            user.resetPasswordCode = undefined;
            user.resetPasswordExpire = undefined;
            await user.save();

            res.status(500);
            throw new Error('Email could not be sent');
        }
    } catch (error) {
        next(error);
    }
};

// @desc    Verify reset code
// @route   POST /api/auth/verify-reset-code
// @access  Public
const verifyResetCode = async (req, res, next) => {
    try {
        const { email, code } = req.body;
        const user = await User.findOne({
            email,
            resetPasswordCode: code,
            resetPasswordExpire: { $gt: Date.now() }
        });

        if (!user) {
            res.status(400);
            throw new Error('Invalid or expired code');
        }

        res.status(200).json({ success: true, message: 'Code verified' });
    } catch (error) {
        next(error);
    }
};

// @desc    Reset password
// @route   PUT /api/auth/reset-password
// @access  Public
const resetPassword = async (req, res, next) => {
    try {
        const { email, code, newPassword } = req.body;
        const user = await User.findOne({
            email,
            resetPasswordCode: code,
            resetPasswordExpire: { $gt: Date.now() }
        });

        if (!user) {
            res.status(400);
            throw new Error('Invalid or expired code');
        }

        // Set new password
        user.password = newPassword;
        user.resetPasswordCode = undefined;
        user.resetPasswordExpire = undefined;
        await user.save();

        res.status(200).json({
            success: true,
            message: 'Password reset successful',
            token: generateToken(user._id)
        });
    } catch (error) {
        next(error);
    }
};



// @desc    Register user
// @route   POST /api/auth/register
// @access  Public
const registerUser = async (req, res, next) => {
    try {
        const { name, email, password, role } = req.body;

        // Check for existing user with case-insensitive regex
        const userExists = await User.findOne({
            email: { $regex: new RegExp(`^${email.trim()}$`, 'i') }
        });

        if (userExists) {
            res.status(400);
            throw new Error('User already exists');
        }

        // Check if user is trying to register as admin
        if (role === 'admin') {
            res.status(400);
            throw new Error('Public registration for admin is not allowed');
        }

        const user = await User.create({
            name,
            email: email.toLowerCase().trim(),
            password,
            role: role || 'student',
            isVerified: true
        });

        if (user) {
            res.status(201).json({
                _id: user._id,
                name: user.name,
                email: user.email,
                role: user.role,
                avatar: user.avatar,
                provider: user.provider,
                token: generateToken(user._id)
            });
        } else {
            res.status(400);
            throw new Error('Invalid user data');
        }
    } catch (error) {
        next(error);
    }
};

// @desc    Authenticate a user
// @route   POST /api/auth/login
// @access  Public
const loginUser = async (req, res, next) => {
    try {
        const { email, password } = req.body;

        // Find user with case-insensitive regex
        const user = await User.findOne({
            email: { $regex: new RegExp(`^${email.trim()}$`, 'i') }
        }).select('+password');

        if (user && (await user.matchPassword(password))) {
            res.json({
                _id: user._id,
                name: user.name,
                email: user.email,
                role: user.role,
                avatar: user.avatar,
                provider: user.provider,
                enrolledCourses: user.enrolledCourses,
                token: generateToken(user._id)
            });
        } else {
            res.status(401);
            throw new Error('Invalid email or password');
        }
    } catch (error) {
        next(error);
    }
};

// @desc    Get user profile
// @route   GET /api/auth/profile
// @access  Private
const getUserProfile = async (req, res, next) => {
    try {
        const user = await User.findById(req.user._id);

        if (user) {
            res.json({
                _id: user._id,
                name: user.name,
                email: user.email,
                role: user.role,
                avatar: user.avatar,
                provider: user.provider,
                enrolledCourses: user.enrolledCourses
            });
        } else {
            res.status(404);
            throw new Error('User not found');
        }
    } catch (error) {
        next(error);
    }
};

// @desc    Update user profile
// @route   PUT /api/auth/profile
// @access  Private
const updateUserProfile = async (req, res, next) => {
    try {
        const user = await User.findById(req.user._id);

        if (user) {
            user.name = req.body.name || user.name;
            user.email = req.body.email || user.email;

            if (req.body.password) {
                user.password = req.body.password;
            }

            const updatedUser = await user.save();

            res.json({
                _id: updatedUser._id,
                name: updatedUser.name,
                email: updatedUser.email,
                role: updatedUser.role,
                enrolledCourses: updatedUser.enrolledCourses,
                token: generateToken(updatedUser._id),
            });
        } else {
            res.status(404);
            throw new Error('User not found');
        }
    } catch (error) {
        next(error);
    }
};

// @desc    Get all users
// @route   GET /api/auth/users
// @access  Private/Admin
const getUsers = async (req, res, next) => {
    try {
        const users = await User.find({});
        res.json(users);
    } catch (error) {
        next(error);
    }
};

// @desc    Delete user
// @route   DELETE /api/auth/users/:id
// @access  Private/Admin
const deleteUser = async (req, res, next) => {
    try {
        const user = await User.findById(req.params.id);

        if (!user) {
            res.status(404);
            throw new Error('User not found');
        }

        // Prevent admin from deleting themselves
        if (user._id.toString() === req.user._id.toString()) {
            res.status(400);
            throw new Error('Admin cannot delete themselves');
        }

        await User.findByIdAndDelete(req.params.id);
        res.json({ message: 'User removed' });
    } catch (error) {
        next(error);
    }
};

// @desc    Update user
// @route   PUT /api/auth/users/:id
// @access  Private/Admin
const updateUser = async (req, res, next) => {
    try {
        const user = await User.findById(req.params.id);

        if (!user) {
            res.status(404);
            throw new Error('User not found');
        }

        // Update user using findByIdAndUpdate to avoid password validation issues
        const updatedUser = await User.findByIdAndUpdate(
            req.params.id,
            {
                name: req.body.name || user.name,
                email: req.body.email || user.email,
                role: req.body.role || user.role
            },
            { new: true, runValidators: true }
        ).select('-password');

        res.json({
            _id: updatedUser._id,
            name: updatedUser.name,
            email: updatedUser.email,
            role: updatedUser.role
        });
    } catch (error) {
        next(error);
    }
};

// @desc    Register teacher (Admin only)
// @route   POST /api/auth/register-teacher
// @access  Private/Admin
const registerTeacher = async (req, res, next) => {
    try {
        const { name, email, password } = req.body;

        const userExists = await User.findOne({ email });

        if (userExists) {
            res.status(400);
            throw new Error('User already exists');
        }

        const teacher = await User.create({
            name,
            email,
            password,
            role: 'teacher'
        });

        if (teacher) {
            res.status(201).json({
                _id: teacher._id,
                name: teacher.name,
                email: teacher.email,
                role: teacher.role
            });
        } else {
            res.status(400);
            throw new Error('Invalid teacher data');
        }
    } catch (error) {
        next(error);
    }
};

// @desc    Social Login (Google/Facebook)
// @route   POST /api/auth/social-login
// @access  Public
const socialLogin = async (req, res, next) => {
    try {
        const { email, name, avatar, provider } = req.body;

        if (!email.endsWith('@gmail.com')) {
            res.status(400);
            throw new Error('Only Gmail addresses are allowed');
        }

        // Check if user exists
        let user = await User.findOne({ email });

        if (user) {
            // User exists, login
            // Optionally update avatar if it's missing or from a social provider
            if (avatar && (!user.avatar || user.avatar === '👤')) {
                user.avatar = avatar;
                await user.save();
            }

            res.json({
                _id: user._id,
                name: user.name,
                email: user.email,
                role: user.role,
                avatar: user.avatar,
                provider: user.provider,
                enrolledCourses: user.enrolledCourses,
                token: generateToken(user._id)
            });
        } else {
            // User doesn't exist, create new
            // Generate random password
            const randomPassword = Math.random().toString(36).slice(-8) + Math.random().toString(36).slice(-8);

            user = await User.create({
                name: name || email.split('@')[0],
                email,
                password: randomPassword,
                avatar: avatar || '👤',
                provider: provider || 'email',
                role: 'student', // Default role
                isVerified: true // Social login emails are pre-verified
            });

            res.status(201).json({
                _id: user._id,
                name: user.name,
                email: user.email,
                role: user.role,
                avatar: user.avatar,
                provider: user.provider,
                enrolledCourses: user.enrolledCourses,
                token: generateToken(user._id)
            });
        }
    } catch (error) {
        next(error);
    }
};

// @desc    Get user's payments
// @route   GET /api/auth/my-payments
// @access  Private
const getMyPayments = async (req, res, next) => {
    try {
        const payments = await Payment.find({ user: req.user._id }).populate('course', 'title price thumbnail');
        res.status(200).json(payments);
    } catch (error) {
        next(error);
    }
};

// Generate JWT
const generateToken = (id) => {
    return jwt.sign({ id }, process.env.JWT_SECRET, {
        expiresIn: '30d'
    });
};

module.exports = {
    registerUser,
    loginUser,
    getUserProfile,
    getUsers,
    deleteUser,
    updateUser,
    updateUserProfile,
    registerTeacher,
    getMyPayments,
    socialLogin,
    forgotPassword,
    verifyResetCode,
    resetPassword,
};
