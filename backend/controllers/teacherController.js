const User = require('../models/User');
const Rating = require('../models/Rating');
const TeacherCourses = require('../models/Course');
const Enrollment = require('../models/Enrollment');
const { CATEGORY } = require('../constants/enums');
const { successResponse, errorResponse } = require('../utils/response');

// ✅ Update Teacher Profile
exports.updateTeacherProfile = async (req, res, next) => {
  try {
    const { teacherId } = req.params;
    const updates = req.body;

    const teacher = await User.findById(teacherId);
    if (!teacher || teacher.category !== CATEGORY.TEACHER) {
      return errorResponse(res, 'Teacher not found', 404);
    }

    const allowedFields = [
      'fullName', 'phone', 'email', 'address', 'cityArea', 
      'board', 'qualification', 'image', 'about',
      'subjects', 'classes', 'mode',
      'hourlyFee', 'offlineFee', 'onlineFee', 'packageFee',
      'creditHours', 'experienceYears'
    ];
    
    Object.keys(updates).forEach(key => {
      if (allowedFields.includes(key)) {
        // Don't allow email updates
        if (key === 'email') return;
        teacher[key] = updates[key];
      }
    });

    await teacher.save();
    return successResponse(res, 'Teacher profile updated successfully', teacher);
  } catch (err) {
    next(err);
  }
};

// ✅ Add or Update Rating (by Student)
exports.rateTeacher = async (req, res, next) => {
  try {
    const { teacherId } = req.params;
    const { studentId, rating, comment } = req.body;

    if (!rating || rating < 1 || rating > 5)
      return errorResponse(res, 'Rating must be between 1 and 5');

    const teacher = await User.findById(teacherId);
    if (!teacher || teacher.category !== CATEGORY.TEACHER)
      return errorResponse(res, 'Teacher not found', 404);

    // Check if student already rated
    let existing = await Rating.findOne({ teacher: teacherId, student: studentId });

    if (existing) {
      existing.rating = rating;
      existing.comment = comment;
      await existing.save();
    } else {
      existing = await Rating.create({ teacher: teacherId, student: studentId, rating, comment });
    }

    // Update teacher avgRating dynamically
    const allRatings = await Rating.find({ teacher: teacherId });
    const avgRating = allRatings.reduce((sum, r) => sum + r.rating, 0) / allRatings.length;
    teacher.avgRating = Number(avgRating.toFixed(1));
    await teacher.save();

    return successResponse(res, 'Rating submitted successfully', existing);
  } catch (err) {
    next(err);
  }
};

// ✅ Get all Ratings for a Teacher (with avgRating)
exports.getTeacherRatings = async (req, res, next) => {
  try {
    const { teacherId } = req.params;

    const teacher = await User.findById(teacherId);
    if (!teacher || teacher.category !== CATEGORY.TEACHER)
      return errorResponse(res, 'Teacher not found', 404);

    const ratings = await Rating.find({ teacher: teacherId })
      .populate('student', '_id fullName email phone image')
      .sort({ createdAt: -1 });

    const avgRating = ratings.length
      ? ratings.reduce((sum, r) => sum + r.rating, 0) / ratings.length
      : 0;

    return successResponse(res, 'Teacher ratings fetched successfully', {
      teacherId,
      averageRating: Number(avgRating.toFixed(1)),
      totalRatings: ratings.length,
      ratings
    });
  } catch (err) {
    next(err);
  }
};

// ✅ Get Teacher Profile (detailed view for students)
exports.getTeacherProfile = async (req, res, next) => {
  try {
    const { teacherId } = req.params;

    const teacher = await User.findOne({ 
      _id: teacherId, 
      category: CATEGORY.TEACHER 
    }).select('-password').lean();

    if (!teacher) {
      return errorResponse(res, 'Teacher not found', 404);
    }

    // Get teacher's courses
    const courses = await TeacherCourses.find({ teacher: teacherId })
      .select('title description subject classLevel startDate endDate classDays startTime endTime hourlyFee totalCreditHours demoVideoUrl')
      .lean();

    // Get ratings with student info
    const ratings = await Rating.find({ teacher: teacherId })
      .populate('student', 'fullName image')
      .sort({ createdAt: -1 })
      .limit(10)
      .lean();

    // Calculate average rating
    const allRatings = await Rating.find({ teacher: teacherId });
    const totalRatings = allRatings.length;
    const avgRating = totalRatings > 0
      ? Math.round((allRatings.reduce((sum, r) => sum + r.rating, 0) / totalRatings) * 10) / 10
      : 0;

    // Get total students enrolled in teacher's courses
    const courseIds = courses.map(c => c._id);
    const totalStudents = await Enrollment.countDocuments({ 
      course: { $in: courseIds } 
    });

    // Format response with all fields + alternative names for Flutter
    const teacherProfile = {
      _id: teacher._id,
      fullName: teacher.fullName,
      email: teacher.email,
      phone: teacher.phone,
      category: teacher.category,
      board: teacher.board,
      classes: teacher.classes,
      subjects: teacher.subjects,
      mode: teacher.mode,
      address: teacher.address,
      cityArea: teacher.cityArea,
      qualification: teacher.qualification,
      // Fee info
      hourlyFee: teacher.hourlyFee,
      hourlyRate: teacher.hourlyFee,  // Alternative name
      offlineFee: teacher.offlineFee,
      onlineFee: teacher.onlineFee,
      packageFee: teacher.packageFee,
      creditHours: teacher.creditHours,
      // Bio/About
      about: teacher.about || '',
      bio: teacher.about || '',  // Alternative name for Flutter
      // Experience
      experienceYears: teacher.experienceYears || 0,
      experience: teacher.experienceYears || 0,  // Alternative name
      // Profile image
      image: teacher.image || null,
      profilePicUrl: teacher.image || null,  // Alternative name for Flutter
      // Stats
      avgRating,
      rating: avgRating,  // Alternative name
      totalRatings,
      totalCourses: courses.length,
      totalStudents,
      // Related data
      courses,
      recentRatings: ratings,
      // Timestamps
      createdAt: teacher.createdAt,
      updatedAt: teacher.updatedAt
    };

    return successResponse(res, 'Teacher profile fetched successfully', teacherProfile);
  } catch (err) {
    console.error('Get teacher profile error:', err);
    next(err);
  }
};


exports.searchTeachers = async (req, res, next) => {
  try {
    const {
      page = 1,
      limit = 10,
      subject,
      class: classFilter,
      minFee,
      maxFee,
      minRating,
      city,
      name
    } = req.query;

    // ----------------------------------
    // 1) BASE FILTER → Only Teachers
    // ----------------------------------
    const filters = { category: CATEGORY.TEACHER };

    // ----------------------------------
    // 2) OPTIONAL FILTERS (APPLIED ONLY IF PROVIDED)
    // ----------------------------------

    if (subject) filters.subjects = subject;

    if (classFilter) filters.classes = classFilter;

    if (city)
      filters.cityArea = { $regex: city, $options: "i" }; // case-insensitive search

    if (name)
      filters.fullName = { $regex: name, $options: "i" };

    if (minFee || maxFee) {
      filters.hourlyFee = {};
      if (minFee) filters.hourlyFee.$gte = Number(minFee);
      if (maxFee) filters.hourlyFee.$lte = Number(maxFee);
    }

    // ----------------------------------
    // 3) FETCH TEACHERS WITH ALL REQUIRED FIELDS
    // ----------------------------------
    const teachers = await User.find(filters)
      .select("_id fullName phone category board classes subjects mode address cityArea qualification hourlyFee about experienceYears image avgRating") 
      .skip((page - 1) * limit)
      .limit(Number(limit))
      .lean();


    // If no teachers found
    if (teachers.length === 0) {
      return successResponse(res, "No teachers found", {
        page,
        limit,
        total: 0,
        teachers: []
      });
    }

    const teacherIds = teachers.map(t => t._id);

    // ----------------------------------
    // 4) AGGREGATE RATINGS FOR FOUND TEACHERS
    // ----------------------------------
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

    // ----------------------------------
    // 5) MERGE RATING + FILTER BY minRating (optional)
    // ----------------------------------
    const finalTeachers = teachers
      .map(t => ({
        _id: t._id,
        fullName: t.fullName,
        phone: t.phone,
        category: t.category,
        board: t.board,
        classes: t.classes,
        subjects: t.subjects,
        mode: t.mode,
        address: t.address,
        cityArea: t.cityArea,
        qualification: t.qualification,
        hourlyFee: t.hourlyFee,
        // Include missing fields
        about: t.about || '',
        bio: t.about || '',  // Alternative name for Flutter
        experienceYears: t.experienceYears || 0,
        experience: t.experienceYears || 0,  // Alternative name
        image: t.image || null,
        profilePicUrl: t.image || null,  // Alternative name for Flutter
        // Rating info
        avgRating: ratingMap[t._id.toString()]?.avgRating || t.avgRating || 0,
        rating: ratingMap[t._id.toString()]?.avgRating || t.avgRating || 0,  // Alternative name
        totalRatings: ratingMap[t._id.toString()]?.totalRatings || 0
      }))
      .filter(t => !minRating || t.avgRating >= Number(minRating));

    // ----------------------------------
    // 6) COUNT TOTAL TEACHERS (Before Pagination)
    // ----------------------------------
    const total = await User.countDocuments(filters);

    return successResponse(res, "Teachers fetched successfully", {
      page: Number(page),
      limit: Number(limit),
      total,
      teachers: finalTeachers
    });

  } catch (err) {
    next(err);
  }
};


// Teacher creates a new course
exports.createCourses = async (req, res) => {
  try {
    const course = await TeacherCourses.create({
      teacher: req.user._id,          // links the teacher
      title: req.body.title,
      description: req.body.description,
      subject: req.body.subject,
      classLevel: req.body.classLevel,
      startDate: req.body.startDate,
      endDate: req.body.endDate,
      classDays: req.body.classDays,
      startTime: req.body.startTime,
      endTime: req.body.endTime,
      hourlyFee: req.body.hourlyFee,
      totalCreditHours: req.body.totalCreditHours,
      demoVideoUrl: req.body.demoVideoUrl || null
    });

    return res.json({ success: true, course });

  } catch (err) {
    // Check if it's a validation error
    if (err.name === 'ValidationError' && err.errors.demoVideoUrl) {
      return res.status(400).json({ 
        success: false, 
        message: err.errors.demoVideoUrl.message 
      });
    }
    return res.status(500).json({ success: false, error: err.message });
  }
};

// Teacher gets all students enrolled in a specific course
exports.teacherGetAllEnrolledStudent = async (req, res) => {
  try {
    const students = await Enrollment.find({ course: req.params.courseId })
      .populate("student", "fullName email image phone");

    return res.json({ success: true, students });

  } catch (err) {
    return res.status(500).json({ error: err.message });
  }
};

// Teacher updates a course
exports.updateCourse = async (req, res) => {
  try {
    const { courseId } = req.params;
    
    // Find course and verify ownership
    const course = await TeacherCourses.findById(courseId);
    if (!course) {
      return res.status(404).json({ success: false, message: 'Course not found' });
    }
    
    // Verify the teacher owns this course
    if (course.teacher.toString() !== req.user._id.toString()) {
      return res.status(403).json({ 
        success: false, 
        message: 'You are not authorized to update this course' 
      });
    }

    // Update allowed fields
    const allowedFields = [
      'title', 'description', 'subject', 'classLevel',
      'startDate', 'endDate', 'classDays', 'startTime', 'endTime',
      'hourlyFee', 'totalCreditHours', 'demoVideoUrl'
    ];

    Object.keys(req.body).forEach(key => {
      if (allowedFields.includes(key)) {
        course[key] = req.body[key];
      }
    });

    await course.save();
    return res.json({ success: true, course });

  } catch (err) {
    // Check if it's a validation error
    if (err.name === 'ValidationError' && err.errors.demoVideoUrl) {
      return res.status(400).json({ 
        success: false, 
        message: err.errors.demoVideoUrl.message 
      });
    }
    return res.status(500).json({ success: false, error: err.message });
  }
};

// Teacher gets all courses they are offering
exports.getMyCourses = async (req, res) => {
  try {
    // Fetch courses as plain objects
    const courses = await TeacherCourses.find({ teacher: req.user._id }).lean();

    // For each course, fetch enrolled students (only name + email + optional image/phone)
    const coursesWithStudents = await Promise.all(courses.map(async (course) => {
      const enrollments = await Enrollment.find({ course: course._id })
        .populate('student', '_id fullName email image phone');

      const students = enrollments
        .map(e => ({
          studentId: e.student?._id || null,
          fullName: e.student?.fullName || null,
          email: e.student?.email || null,
          image: e.student?.image || null,
          phone: e.student?.phone || null
        }));

      return {
        ...course,
        students
      };
    }));

    return res.json({ success: true, courses: coursesWithStudents });
  } catch (err) {
    return res.status(500).json({ error: err.message });
  }
};

// ✅ Teacher Dashboard - Get dashboard stats
exports.getDashboard = async (req, res) => {
  try {
    const teacherId = req.user._id;

    // 1. Get average rating
    const ratings = await Rating.find({ teacher: teacherId });
    const totalRatings = ratings.length;
    const averageRating = totalRatings > 0
      ? Number((ratings.reduce((sum, r) => sum + r.rating, 0) / totalRatings).toFixed(1))
      : 0;

    // 2. Get all courses by this teacher
    const courses = await TeacherCourses.find({ teacher: teacherId }).lean();
    const courseIds = courses.map(c => c._id);

    // 3. Get total enrolled students (unique students across all courses)
    const enrollments = await Enrollment.find({ course: { $in: courseIds } });
    const uniqueStudentIds = [...new Set(enrollments.map(e => e.student.toString()))];
    const totalStudents = uniqueStudentIds.length;

    // 4. Get today's classes/sessions
    const today = new Date();
    const dayNames = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
    const todayName = dayNames[today.getDay()];
    
    const todaysSessions = courses.filter(course => {
      // Check if course is active (between start and end date)
      const startDate = new Date(course.startDate);
      const endDate = new Date(course.endDate);
      const isActive = today >= startDate && today <= endDate;
      
      // Check if today is one of the class days
      const hasClassToday = course.classDays && course.classDays.includes(todayName);
      
      return isActive && hasClassToday;
    });

    // 5. Calculate current month earnings
    const currentMonth = today.getMonth();
    const currentYear = today.getFullYear();
    const startOfMonth = new Date(currentYear, currentMonth, 1);
    const endOfMonth = new Date(currentYear, currentMonth + 1, 0, 23, 59, 59);

    // Get enrollments made this month
    const thisMonthEnrollments = await Enrollment.find({
      course: { $in: courseIds },
      enrolledAt: { $gte: startOfMonth, $lte: endOfMonth }
    }).populate('course', 'hourlyFee totalCreditHours');

    let currentMonthEarning = 0;
    thisMonthEnrollments.forEach(enrollment => {
      if (enrollment.course) {
        const courseFee = (enrollment.course.hourlyFee || 0) * (enrollment.course.totalCreditHours || 1);
        currentMonthEarning += courseFee;
      }
    });

    // 6. Calculate total earnings (all time)
    let totalEarning = 0;
    const allEnrollments = await Enrollment.find({ course: { $in: courseIds } })
      .populate('course', 'hourlyFee totalCreditHours');
    
    allEnrollments.forEach(enrollment => {
      if (enrollment.course) {
        const courseFee = (enrollment.course.hourlyFee || 0) * (enrollment.course.totalCreditHours || 1);
        totalEarning += courseFee;
      }
    });

    const dashboardData = {
      averageRating,
      totalRatings,
      totalStudents,
      totalCourses: courses.length,
      todaysSessions: todaysSessions.length,
      currentMonthEarning,
      totalEarning
    };

    return successResponse(res, 'Dashboard data fetched successfully', dashboardData);
  } catch (err) {
    console.error('Dashboard error:', err);
    return errorResponse(res, 'Failed to fetch dashboard data', 500);
  }
};

