const Rating = require('../models/Rating');
const Enrollment = require('../models/Enrollment');
const Course = require('../models/Course');
const User = require('../models/User');
const { successResponse, errorResponse, createdResponse } = require('../utils/response');

// Check if student is enrolled in any course of the teacher
const isStudentEnrolledWithTeacher = async (studentId, teacherId) => {
  // Find all courses by this teacher
  const teacherCourses = await Course.find({ teacher: teacherId }).select('_id');
  const courseIds = teacherCourses.map(c => c._id);

  if (courseIds.length === 0) return false;

  // Check if student is enrolled in any of these courses
  const enrollment = await Enrollment.findOne({
    student: studentId,
    course: { $in: courseIds }
  });

  return !!enrollment;
};

// Create a rating for a teacher
exports.createRating = async (req, res) => {
  try {
    const studentId = req.user._id;
    const { teacherId, rating, comment } = req.body;

    // Validate required fields
    if (!teacherId || !rating) {
      return errorResponse(res, 'Teacher ID and rating are required');
    }

    // Validate rating value
    if (rating < 1 || rating > 5) {
      return errorResponse(res, 'Rating must be between 1 and 5');
    }

    // Check if teacher exists and is actually a teacher
    const teacher = await User.findById(teacherId);
    if (!teacher) {
      return errorResponse(res, 'Teacher not found', 404);
    }
    if (teacher.category !== 'teacher') {
      return errorResponse(res, 'You can only rate teachers');
    }

    // Check if student is enrolled in any course of this teacher
    const isEnrolled = await isStudentEnrolledWithTeacher(studentId, teacherId);
    if (!isEnrolled) {
      return errorResponse(res, 'You must be enrolled in at least one course of this teacher to rate them', 403);
    }

    // Check if student has already rated this teacher
    const existingRating = await Rating.findOne({ student: studentId, teacher: teacherId });
    if (existingRating) {
      return errorResponse(res, 'You have already rated this teacher. Use update instead.');
    }

    // Create the rating
    const newRating = await Rating.create({
      teacher: teacherId,
      student: studentId,
      rating,
      comment: comment?.trim() || ''
    });

    return createdResponse(res, 'Rating submitted successfully', newRating);
  } catch (error) {
    console.error('Create rating error:', error);
    return errorResponse(res, 'Failed to submit rating', 500);
  }
};

// Update an existing rating
exports.updateRating = async (req, res) => {
  try {
    const studentId = req.user._id;
    const { ratingId } = req.params;
    const { rating, comment } = req.body;

    // Find the rating
    const existingRating = await Rating.findById(ratingId);
    if (!existingRating) {
      return errorResponse(res, 'Rating not found', 404);
    }

    // Check if this rating belongs to the student
    if (existingRating.student.toString() !== studentId.toString()) {
      return errorResponse(res, 'You can only update your own ratings', 403);
    }

    // Validate rating value if provided
    if (rating && (rating < 1 || rating > 5)) {
      return errorResponse(res, 'Rating must be between 1 and 5');
    }

    // Update fields
    if (rating) existingRating.rating = rating;
    if (comment !== undefined) existingRating.comment = comment.trim();

    await existingRating.save();

    return successResponse(res, 'Rating updated successfully', existingRating);
  } catch (error) {
    console.error('Update rating error:', error);
    return errorResponse(res, 'Failed to update rating', 500);
  }
};

// Delete a rating
exports.deleteRating = async (req, res) => {
  try {
    const studentId = req.user._id;
    const { ratingId } = req.params;

    const existingRating = await Rating.findById(ratingId);
    if (!existingRating) {
      return errorResponse(res, 'Rating not found', 404);
    }

    // Check if this rating belongs to the student
    if (existingRating.student.toString() !== studentId.toString()) {
      return errorResponse(res, 'You can only delete your own ratings', 403);
    }

    await Rating.findByIdAndDelete(ratingId);

    return successResponse(res, 'Rating deleted successfully');
  } catch (error) {
    console.error('Delete rating error:', error);
    return errorResponse(res, 'Failed to delete rating', 500);
  }
};

// Get all ratings for a teacher
exports.getTeacherRatings = async (req, res) => {
  try {
    const { teacherId } = req.params;

    const ratings = await Rating.find({ teacher: teacherId })
      .populate('student', 'fullName profilePic')
      .sort({ createdAt: -1 });

    // Calculate average rating
    const totalRatings = ratings.length;
    const averageRating = totalRatings > 0
      ? (ratings.reduce((sum, r) => sum + r.rating, 0) / totalRatings).toFixed(1)
      : 0;

    return successResponse(res, 'Teacher ratings fetched successfully', {
      averageRating: parseFloat(averageRating),
      totalRatings,
      ratings
    });
  } catch (error) {
    console.error('Get teacher ratings error:', error);
    return errorResponse(res, 'Failed to fetch teacher ratings', 500);
  }
};

// Get student's own ratings (ratings they've given)
exports.getMyRatings = async (req, res) => {
  try {
    const studentId = req.user._id;

    const ratings = await Rating.find({ student: studentId })
      .populate('teacher', 'fullName profilePic')
      .sort({ createdAt: -1 });

    return successResponse(res, 'Your ratings fetched successfully', ratings);
  } catch (error) {
    console.error('Get my ratings error:', error);
    return errorResponse(res, 'Failed to fetch your ratings', 500);
  }
};

// Get student's rating for a specific teacher
exports.getMyRatingForTeacher = async (req, res) => {
  try {
    const studentId = req.user._id;
    const { teacherId } = req.params;

    const rating = await Rating.findOne({ student: studentId, teacher: teacherId });

    if (!rating) {
      return successResponse(res, 'No rating found for this teacher', null);
    }

    return successResponse(res, 'Rating fetched successfully', rating);
  } catch (error) {
    console.error('Get rating for teacher error:', error);
    return errorResponse(res, 'Failed to fetch rating', 500);
  }
};

// Check if student has rated a teacher (returns {hasRated: bool})
exports.checkIfRated = async (req, res) => {
  try {
    const studentId = req.user._id;
    const { teacherId } = req.params;

    const rating = await Rating.findOne({ student: studentId, teacher: teacherId });

    return successResponse(res, 'Rating check completed', {
      hasRated: !!rating
    });
  } catch (error) {
    console.error('Check if rated error:', error);
    return errorResponse(res, 'Failed to check rating status', 500);
  }
};
