const express = require('express');
const router = express.Router();
const {
    getCourses,
    getCourseById,
    createCourse,
    updateCourse,
    deleteCourse,
    enrollCourse,
    getMyCourses,
    updateProgress,
    getAllEnrollments
} = require('../controllers/courseController');
const { protect, authorize } = require('../middleware/authMiddleware');

router.route('/')
    .get(getCourses)
    .post(protect, authorize('teacher', 'admin'), createCourse);

router.get('/my-courses', protect, getMyCourses);
router.get('/admin/enrollments', protect, authorize('admin'), getAllEnrollments);

router.route('/:id')
    .get(getCourseById)
    .put(protect, authorize('teacher', 'admin'), updateCourse)
    .delete(protect, authorize('teacher', 'admin'), deleteCourse);

router.route('/:id/enroll')
    .post(protect, enrollCourse);

router.route('/:id/progress')
    .put(protect, updateProgress);

module.exports = router;
