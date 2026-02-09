const mongoose = require('mongoose');
const dotenv = require('dotenv');
const Course = require('./models/Course');
const User = require('./models/User');

dotenv.config();

const checkData = async () => {
    try {
        await mongoose.connect(process.env.MONGODB_URI);
        console.log('MongoDB Connected');

        const courses = await Course.find().populate('instructor');
        console.log('Courses:', courses.length);
        courses.forEach(c => {
            console.log(`Course: ${c.title}, Instructor: ${c.instructor ? c.instructor.name : 'NULL'} (${c.instructor ? c.instructor._id : 'N/A'})`);
        });

        const users = await User.find();
        console.log('Users:', users.length);
        users.forEach(u => {
            console.log(`User: ${u.name} (${u._id}) - ${u.role}`);
        });

        process.exit();
    } catch (error) {
        console.error(error);
        process.exit(1);
    }
};

checkData();
