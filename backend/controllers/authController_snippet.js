// @desc    Social Login (Google/Facebook)
// @route   POST /api/auth/social-login
// @access  Public
const socialLogin = async (req, res, next) => {
    try {
        const { email, name, avatar, provider } = req.body;

        // Check if user exists
        let user = await User.findOne({ email });

        if (user) {
            // User exists, login
            res.json({
                _id: user._id,
                name: user.name,
                email: user.email,
                role: user.role,
                avatar: user.avatar,
                enrolledCourses: user.enrolledCourses,
                token: generateToken(user._id)
            });
        } else {
            // User doesn't exist, create new
            // Generate random password
            const randomPassword = Math.random().toString(36).slice(-8) + Math.random().toString(36).slice(-8);

            user = await User.create({
                name,
                email,
                password: randomPassword,
                avatar: avatar || 'https://via.placeholder.com/150',
                role: 'student' // Default role
            });

            res.status(201).json({
                _id: user._id,
                name: user.name,
                email: user.email,
                role: user.role,
                avatar: user.avatar,
                enrolledCourses: user.enrolledCourses,
                token: generateToken(user._id)
            });
        }
    } catch (error) {
        next(error);
    }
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
    socialLogin
};
