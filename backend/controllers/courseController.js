const Course = require('../models/Course');
const Rating = require('../models/Rating');
const { successResponse, errorResponse } = require('../utils/response');

exports.getAllCourses = async (req, res) => {
  try {
    // populate teacher as full object (exclude password) and return plain JS objects
    const courses = await Course.find()
      .populate({ path: 'teacher', select: '-password' })
      .lean();

    // Get all teacher IDs to fetch ratings
    const teacherIds = [...new Set(courses.map(c => c.teacher?._id).filter(Boolean))];
    
    // Aggregate ratings for all teachers
    const ratingAgg = await Rating.aggregate([
      { $match: { teacher: { $in: teacherIds } } },
      {
        $group: {
          _id: "$teacher",
          avgRating: { $avg: "$rating" },
          totalRatings: { $sum: 1 }
        }
      }
    ]);

    const ratingMap = {};
    ratingAgg.forEach(r => {
      ratingMap[r._id.toString()] = {
        avgRating: Number(r.avgRating.toFixed(1)),
        totalRatings: r.totalRatings
      };
    });

    // Transform each course to include the requested teacher fields
    const transformed = courses.map(course => {
      const teacher = course.teacher || {};
      const teacherRating = teacher._id ? ratingMap[teacher._id.toString()] : null;

      return {
        courseId: course._id,
        courseName: course.title,
        demoVideoUrl: course.demoVideoUrl || null,
        subject: course.subject,
        classLevel: course.classLevel,
        startDate: course.startDate,
        endDate: course.endDate,
        classDays: course.classDays,
        startTime: course.startTime,
        endTime: course.endTime,
        studentCount: course.studentCount || 0,
        createdAt: course.createdAt,
        updatedAt: course.updatedAt,
        // teacher object with all required fields
        teacher: {
          teacherProfileId: teacher._id || null,
          profilePicUrl: teacher.image || null,
          image: teacher.image || null,
          fullName: teacher.fullName || null,
          phone: teacher.phone || null,
          email: teacher.email || null,
          // Rating info
          rating: teacherRating?.avgRating || teacher.avgRating || 0,
          avgRating: teacherRating?.avgRating || teacher.avgRating || 0,
          totalRatings: teacherRating?.totalRatings || 0,
          // Location
          cityArea: teacher.cityArea || null,
          address: teacher.address || null,
          // Fee info
          perHourRate: course.hourlyFee != null ? course.hourlyFee : (teacher.hourlyFee != null ? teacher.hourlyFee : null),
          hourlyFee: course.hourlyFee != null ? course.hourlyFee : (teacher.hourlyFee != null ? teacher.hourlyFee : null),
          // Bio/About
          about: teacher.about || '',
          bio: teacher.about || '',
          // Experience
          experienceYears: teacher.experienceYears || 0,
          experience: teacher.experienceYears || 0,
          // Teaching info
          subjects: teacher.subjects || [],
          classes: teacher.classes || [],
          qualification: teacher.qualification || null,
          mode: teacher.mode || null,
          board: teacher.board || null,
          // Course reference
          courseName: course.title,
          courseId: course._id,
          demoVideoUrl: course.demoVideoUrl || null
        }
      };
    });

    return res.status(200).json({ success: true, data: transformed });
  } catch (error) {
    console.error('Error fetching courses:', error);
    return res.status(500).json({ success: false, message: error.message || 'Internal Server Error' });
  }
};
