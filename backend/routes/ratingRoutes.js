const express = require('express');
const router = express.Router();
const ratingController = require('../controllers/ratingController');

// Student creates a rating for a teacher
router.post('/', ratingController.createRating);

// Student updates their rating
router.put('/:ratingId', ratingController.updateRating);

// Student deletes their rating
router.delete('/:ratingId', ratingController.deleteRating);

// Get all ratings given by the logged-in student
router.get('/my', ratingController.getMyRatings);

// Get student's rating for a specific teacher
router.get('/my/teacher/:teacherId', ratingController.getMyRatingForTeacher);

// Check if student has rated a teacher (returns {hasRated: bool})
router.get('/check/:teacherId', ratingController.checkIfRated);

// Get all ratings for a specific teacher (public)
router.get('/teacher/:teacherId', ratingController.getTeacherRatings);

module.exports = router;
