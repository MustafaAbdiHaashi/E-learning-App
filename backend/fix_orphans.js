const mongoose = require('mongoose');
const dotenv = require('dotenv');
const Course = require('./models/Course');
const User = require('./models/User');

dotenv.config();

const fixOrphans = async () => {
    try {
        await mongoose.connect(process.env.MONGODB_URI);
        console.log('MongoDB Connected');

        // Find a valid teacher or admin
        const admin = await User.findOne({ role: 'admin' });
        const teacher = await User.findOne({ role: 'teacher' });

        const validUserId = teacher ? teacher._id : (admin ? admin._id : null);

        if (!validUserId) {
            console.log('No valid user found to assign courses to.');
            process.exit(1);
        }

        console.log(`Assigning orphaned courses to User ID: ${validUserId}`);

        const courses = await Course.find().populate('instructor');

        for (const course of courses) {
            if (!course.instructor) {
                console.log(`Fixing course: ${course.title}`);
                course.instructor = validUserId;
                await course.save();
            }
        }

        console.log('Done!');
        process.exit();
    } catch (error) {
        console.error(error);
        process.exit(1);
    }
};

fixOrphans();
