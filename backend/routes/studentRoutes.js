const express = require('express');
const router = express.Router();
const enrollment = require('../controllers/enrollment');

// Test route
router.get('/test', (req, res) => {
  res.json({ success: true, message: 'Student routes working', user: req.user?._id });
});

// ✅ Browse all available courses
router.get('/courses', enrollment.getAllAvailableCourses);

// ✅ Student enrolled in course
router.post('/courses/:courseId/enroll', enrollment.enrollInCourse);  

// ✅ Get student's enrolled courses
router.get('/my/enrollments', enrollment.getAllCourses);  

// ✅ Check if student is enrolled with a specific teacher
router.get('/enrolled-with/:teacherId', enrollment.checkEnrolledWithTeacher);

module.exports = router;