const express = require('express');
const router = express.Router();
const teacherController = require('../controllers/teacherController');

// ✅ Update teacher profile
router.put('/:teacherId/profile', teacherController.updateTeacherProfile);

// ✅ Student rates a teacher
router.post('/:teacherId/rate', teacherController.rateTeacher);

// ✅ Get all ratings + average rating for a teacher
router.get('/:teacherId/ratings', teacherController.getTeacherRatings);

// ✅ Get teacher full profile (for student viewing)
router.get('/:teacherId/profile', teacherController.getTeacherProfile);


// ✅ Get all teacher by search
router.get('/search', teacherController.searchTeachers);

// ✅ Teacher register course
router.post('/courses', teacherController.createCourses);

// ✅ Teacher update course
router.put('/courses/:courseId', teacherController.updateCourse);

// ✅ Teacher See All enrolled student
router.get('/courses/:courseId/students', teacherController.teacherGetAllEnrolledStudent);

router.get('/my-courses', teacherController.getMyCourses);

// ✅ Teacher Dashboard - Get stats (ratings, students, earnings, today's sessions)
router.get('/dashboard', teacherController.getDashboard);


module.exports = router;
