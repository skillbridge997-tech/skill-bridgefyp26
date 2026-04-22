const Course = require("../models/Course");
const Enrollment = require("../models/Enrollment");

// Student enrolls in a course
exports.enrollInCourse = async (req, res) => {
  try {
    const { courseId } = req.params;

    console.log('Enrollment request received:', { courseId, studentId: req.user?._id });

    // Verify course exists
    const course = await Course.findById(courseId);
    if (!course) {
      return res.status(404).json({ success: false, message: "Course not found" });
    }

    // Prevent a course's teacher from enrolling in their own course
    if (course.teacher && req.user && course.teacher.toString() === req.user._id.toString()) {
      return res.status(403).json({ success: false, message: "Teachers cannot enroll in their own course" });
    }

    // Check if already enrolled
    const alreadyEnrolled = await Enrollment.findOne({
      course: courseId,
      student: req.user._id
    });

    if (alreadyEnrolled) {
      return res.status(400).json({ success: false, message: "Already enrolled" });
    }

    // Create enrollment
    const enrollment = await Enrollment.create({
      course: courseId,
      student: req.user._id
    });

    // Increment student count in course
    await Course.findByIdAndUpdate(courseId, { $inc: { studentCount: 1 } });

    console.log('Enrollment created successfully:', enrollment._id);

    return res.json({ success: true, enrollment });

  } catch (err) {
    console.error('Enrollment error:', err);
    return res.status(500).json({ success: false, error: err.message });
  }
};

// Student sees all available courses (browse courses)
exports.getAllAvailableCourses = async (req, res) => {
  try {
    const courses = await Course.find()
      .populate("teacher", "fullName email avgRating experienceYears phone")
      .sort({ createdAt: -1 });

    return res.json({ success: true, courses });
  } catch (err) {
    return res.status(500).json({ error: err.message });
  }
};

// Student sees all their enrolled courses
exports.getAllCourses = async (req, res) => {
  try {
    const enrollments = await Enrollment.find({ student: req.user._id })
      .populate("course");  // shows course details

    return res.json({ success: true, enrollments });
  } catch (err) {
    return res.status(500).json({ error: err.message });
  }
};

// Check if student is enrolled with a specific teacher (any of their courses)
exports.checkEnrolledWithTeacher = async (req, res) => {
  try {
    const studentId = req.user._id;
    const { teacherId } = req.params;

    // Find all courses by this teacher
    const teacherCourses = await Course.find({ teacher: teacherId }).select('_id');
    const courseIds = teacherCourses.map(c => c._id);

    if (courseIds.length === 0) {
      return res.json({ success: true, data: { isEnrolled: false } });
    }

    // Check if student is enrolled in any of these courses
    const enrollment = await Enrollment.findOne({
      student: studentId,
      course: { $in: courseIds }
    });

    return res.json({ 
      success: true, 
      data: { isEnrolled: !!enrollment }
    });
  } catch (err) {
    console.error('Check enrollment error:', err);
    return res.status(500).json({ success: false, error: err.message });
  }
};
