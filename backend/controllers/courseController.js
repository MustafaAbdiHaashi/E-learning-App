const Course = require('../models/Course');
const User = require('../models/User');
const Enrollment = require('../models/Enrollment');
const Payment = require('../models/Payment');
const Message = require('../models/Message');
const crypto = require('crypto');

// @desc    Get all courses
// @route   GET /api/courses
// @access  Public
const getCourses = async (req, res, next) => {
    try {
        const courses = await Course.find().populate('instructor', 'name email');
        res.status(200).json(courses);
    } catch (error) {
        next(error);
    }
};

// @desc    Get single course
// @route   GET /api/courses/:id
// @access  Public
const getCourseById = async (req, res, next) => {
    try {
        const course = await Course.findById(req.params.id).populate('instructor', 'name email');
        if (!course) {
            res.status(404);
            throw new Error('Course not found');
        }
        res.status(200).json(course);
    } catch (error) {
        next(error);
    }
};

// @desc    Create new course
// @route   POST /api/courses
// @access  Private/Teacher
const createCourse = async (req, res, next) => {
    try {
        const { title, description, price, category, content, thumbnail } = req.body;

        const course = await Course.create({
            title,
            description,
            price,
            category,
            content,
            thumbnail,
            instructor: req.user._id
        });

        res.status(201).json(course);
    } catch (error) {
        next(error);
    }
};

// @desc    Update course
// @route   PUT /api/courses/:id
// @access  Private/Teacher
const updateCourse = async (req, res, next) => {
    try {
        let course = await Course.findById(req.params.id);

        if (!course) {
            res.status(404);
            throw new Error('Course not found');
        }

        // Make sure user is course instructor
        if (course.instructor.toString() !== req.user._id.toString() && req.user.role !== 'admin') {
            res.status(401);
            throw new Error('User not authorized to update this course');
        }

        course = await Course.findByIdAndUpdate(req.params.id, req.body, {
            new: true,
            runValidators: true
        });

        res.status(200).json(course);
    } catch (error) {
        next(error);
    }
};

// @desc    Delete course
// @route   DELETE /api/courses/:id
// @access  Private/Teacher
const deleteCourse = async (req, res, next) => {
    try {
        const course = await Course.findById(req.params.id);

        if (!course) {
            res.status(404);
            throw new Error('Course not found');
        }

        // Make sure user is course instructor or admin
        if (course.instructor.toString() !== req.user._id.toString() && req.user.role !== 'admin') {
            res.status(401);
            throw new Error('User not authorized to delete this course');
        }

        // 1. Remove course ID from all users' enrolledCourses array
        await User.updateMany(
            { enrolledCourses: course._id },
            { $pull: { enrolledCourses: course._id } }
        );

        // 2. Delete all Enrollments associated with this course
        await Enrollment.deleteMany({ course: course._id });

        // 3. Delete all Payments associated with this course
        await Payment.deleteMany({ course: course._id });

        // 4. Delete all Messages associated with this course
        await Message.deleteMany({ course: course._id });

        // 5. Finally delete the course itself
        await course.deleteOne();

        res.status(200).json({ message: 'Course removed from all dashboards' });
    } catch (error) {
        next(error);
    }
};

// @desc    Enroll in a course
// @route   POST /api/courses/:id/enroll
// @access  Private/Student
const enrollCourse = async (req, res, next) => {
    try {
        const course = await Course.findById(req.params.id);

        if (!course) {
            res.status(404);
            throw new Error('Course not found');
        }

        // Check if user is already enrolled
        const existingEnrollment = await Enrollment.findOne({
            student: req.user._id,
            course: course._id
        });

        if (existingEnrollment) {
            res.status(400);
            throw new Error('User already enrolled');
        }

        // 1. Create Simulated Payment
        await Payment.create({
            user: req.user._id,
            course: course._id,
            amount: course.price,
            paymentMethod: 'Simulated',
            transactionId: `TXN-${crypto.randomBytes(8).toString('hex').toUpperCase()}`,
            status: 'completed'
        });

        // 2. Create Enrollment
        const enrollment = await Enrollment.create({
            student: req.user._id,
            course: course._id,
            status: 'ongoing',
            progress: 0
        });

        // 3. Update Course enrolledStudents
        if (!course.enrolledStudents.includes(req.user._id)) {
            course.enrolledStudents.push(req.user._id);
            await course.save();
        }

        // 4. Update User enrolledCourses
        const user = await User.findById(req.user._id);
        if (!user.enrolledCourses.includes(course._id)) {
            user.enrolledCourses.push(course._id);
            await user.save();
        }

        res.status(200).json({
            message: 'Enrolled successfully',
            enrollmentId: enrollment._id,
            courseId: course._id
        });
    } catch (error) {
        next(error);
    }
};

// @desc    Get user's enrolled courses with progress
// @route   GET /api/courses/my-courses
// @access  Private
const getMyCourses = async (req, res, next) => {
    try {
        const enrollments = await Enrollment.find({ student: req.user._id })
            .populate({
                path: 'course',
                populate: {
                    path: 'instructor',
                    select: 'name'
                }
            });

        res.status(200).json(enrollments);
    } catch (error) {
        next(error);
    }
};

// @desc    Update course progress
// @route   PUT /api/courses/:id/progress
// @access  Private
const updateProgress = async (req, res, next) => {
    try {
        const { lessonTitle } = req.body;
        const enrollment = await Enrollment.findOne({
            student: req.user._id,
            course: req.params.id
        }).populate('course');

        if (!enrollment) {
            res.status(404);
            throw new Error('Enrollment not found');
        }

        if (lessonTitle && !enrollment.completedLessons.includes(lessonTitle)) {
            enrollment.completedLessons.push(lessonTitle);

            // Calculate progress based on number of lessons
            const totalLessons = enrollment.course.content.length;
            if (totalLessons > 0) {
                enrollment.progress = Math.round((enrollment.completedLessons.length / totalLessons) * 100);
            }

            if (enrollment.progress === 100) {
                enrollment.status = 'completed';
                enrollment.completedAt = Date.now();
            }

            await enrollment.save();
        }

        res.status(200).json(enrollment);
    } catch (error) {
        next(error);
    }
};

// @desc    Get all enrollments (Admin only)
// @route   GET /api/courses/admin/enrollments
// @access  Private/Admin
const getAllEnrollments = async (req, res, next) => {
    try {
        const enrollments = await Enrollment.find()
            .populate('student', 'name email avatar')
            .populate('course', 'title price thumbnail')
            .sort('-enrolledAt');

        res.status(200).json(enrollments);
    } catch (error) {
        next(error);
    }
};

module.exports = {
    getCourses,
    getCourseById,
    createCourse,
    updateCourse,
    deleteCourse,
    enrollCourse,
    getMyCourses,
    updateProgress,
    getAllEnrollments
};
