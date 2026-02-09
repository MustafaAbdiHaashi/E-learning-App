const mongoose = require('mongoose');
const dotenv = require('dotenv');
const User = require('./models/User');
const Course = require('./models/Course');

dotenv.config();

const users = [
    {
        name: 'Admin User',
        email: 'admin@elearning.com',
        password: 'admin123',
        role: 'admin'
    },
    {
        name: 'Sarah Johnson',
        email: 'sarah@teacher.com',
        password: 'teacher123',
        role: 'teacher'
    },
    {
        name: 'John Student',
        email: 'student@elearning.com',
        password: 'student123',
        role: 'student'
    }
];

const courses = [
    {
        title: 'Mastering Flutter Development',
        description: 'Complete guide to building cross-platform apps with Flutter and Dart.',
        price: 99.99,
        category: 'Development',
        thumbnail: '💻',
        content: [
            { title: 'Introduction to Flutter', duration: '5:24', videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4' },
            { title: 'Setting up the Environment', duration: '12:15', videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4' },
            { title: 'Your First Flutter App', duration: '15:30', videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4' }
        ]
    },
    {
        title: 'Modern UI/UX Design',
        description: 'Learn how to design beautiful interfaces using Figma and Adobe XD.',
        price: 79.99,
        category: 'Design',
        thumbnail: '🎨',
        content: [
            { title: 'Design Principles', duration: '8:45', videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4' },
            { title: 'Introduction to Figma', duration: '10:20', videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4' },
            { title: 'Prototyping in Adobe XD', duration: '14:50', videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4' }
        ]
    }
];

const importData = async () => {
    try {
        await mongoose.connect(process.env.MONGODB_URI);

        await User.deleteMany();
        await Course.deleteMany();

        const createdUsers = await User.create(users);

        const teacherId = createdUsers[1]._id;

        const sampleCourses = courses.map(course => {
            return { ...course, instructor: teacherId };
        });

        await Course.insertMany(sampleCourses);

        console.log('Data Imported!');
        process.exit();
    } catch (error) {
        console.error(`${error}`);
        process.exit(1);
    }
};

const destroyData = async () => {
    try {
        await mongoose.connect(process.env.MONGODB_URI);

        await User.deleteMany();
        await Course.deleteMany();

        console.log('Data Destroyed!');
        process.exit();
    } catch (error) {
        console.error(`${error}`);
        process.exit(1);
    }
};

if (process.argv[2] === '-d') {
    destroyData();
} else {
    importData();
}
