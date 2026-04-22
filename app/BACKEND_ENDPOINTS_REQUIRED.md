# 🔧 BACKEND FIX: Required Course Endpoints

## ❌ Current Problem

Your Flutter app is trying to call:
```
GET /api/student/courses
```

But your backend returns:
```
404 Cannot GET /api/student/courses
```

This means this route doesn't exist in your backend.

---

## ✅ Solution: Implement Required Backend Endpoints

### Option 1: Simple Implementation (Recommended)

Create a single endpoint that returns all courses:

**Endpoint:** `GET /api/courses`

**Purpose:** Returns all available courses for students to browse

**Backend Code (Express.js):**

```javascript
// routes/courses.js or in your main routes file

const express = require('express');
const router = express.Router();
const TeacherCourses = require('../models/TeacherCourses'); // Your course model
const { protect } = require('../middleware/auth'); // Your auth middleware

// @route   GET /api/courses
// @desc    Get all courses (for students to browse)
// @access  Private (requires authentication)
router.get('/api/courses', protect, async (req, res) => {
  try {
    const courses = await TeacherCourses.find()
      .populate('teacher', 'fullName email avgRating experienceYears profilePicUrl')
      .sort({ createdAt: -1 });

    res.status(200).json({
      success: true,
      courses: courses
    });
  } catch (error) {
    console.error('Error fetching courses:', error);
    res.status(500).json({
      success: false,
      message: 'Server error fetching courses'
    });
  }
});

module.exports = router;
```

---

### Option 2: Keep Original Endpoint Structure

If you prefer `/api/student/courses`:

**Endpoint:** `GET /api/student/courses`

**Backend Code:**

```javascript
// routes/student.js

const express = require('express');
const router = express.Router();
const TeacherCourses = require('../models/TeacherCourses');
const { protect } = require('../middleware/auth');

// @route   GET /api/student/courses
// @desc    Get all courses for students
// @access  Private
router.get('/api/student/courses', protect, async (req, res) => {
  try {
    const courses = await TeacherCourses.find()
      .populate('teacher', 'fullName email avgRating experienceYears profilePicUrl')
      .sort({ createdAt: -1 });

    res.status(200).json({
      success: true,
      courses: courses
    });
  } catch (error) {
    console.error('Error fetching courses:', error);
    res.status(500).json({
      success: false,
      message: 'Server error fetching courses'
    });
  }
});

module.exports = router;
```

**Don't forget to register the route in your main server file:**

```javascript
// server.js or app.js

const studentRoutes = require('./routes/student');
app.use('/api/student', studentRoutes);
```

---

## 📋 All Required Endpoints

Here are ALL the endpoints your Flutter app needs:

### 1. Browse Courses (Students)
```
GET /api/courses
```
**Response:**
```json
{
  "success": true,
  "courses": [
    {
      "_id": "course_id",
      "teacher": {
        "_id": "teacher_id",
        "fullName": "Ahmed Hassan",
        "email": "ahmed@example.com",
        "avgRating": 4.5,
        "experienceYears": 5
      },
      "title": "Advanced Physics",
      "description": "Learn advanced physics concepts",
      "subject": "Physics",
      "classLevel": "Intermediate",
      "startDate": "2025-01-15",
      "endDate": "2025-03-15",
      "classDays": ["Monday", "Wednesday"],
      "startTime": "10:00",
      "endTime": "11:30",
      "hourlyFee": 500,
      "totalCreditHours": 40,
      "studentCount": 10
    }
  ]
}
```

### 2. Enroll in Course (Students)
```
POST /api/student/courses/:courseId/enroll
```
**Request:** No body required (student ID from token)
**Response:**
```json
{
  "success": true,
  "enrollment": {
    "_id": "enrollment_id",
    "student": "student_id",
    "course": "course_id",
    "createdAt": "2025-12-07T..."
  }
}
```

### 3. Get My Enrollments (Students)
```
GET /api/student/my/enrollments
```
**Response:**
```json
{
  "success": true,
  "enrollments": [
    {
      "_id": "enrollment_id",
      "student": "student_id",
      "course": {
        "_id": "course_id",
        "title": "Advanced Physics",
        "description": "...",
        "teacher": "teacher_id",
        "subject": "Physics",
        "classLevel": "Intermediate"
      },
      "createdAt": "2025-12-07T..."
    }
  ]
}
```

### 4. Get Teacher's Courses (Teachers)
```
GET /api/teacher/my-courses
```
**Response:**
```json
{
  "success": true,
  "courses": [
    {
      "_id": "course_id",
      "teacher": "teacher_id",
      "title": "Advanced Physics",
      "description": "...",
      "subject": "Physics",
      "classLevel": "Intermediate",
      "startDate": "2025-01-15",
      "endDate": "2025-03-15",
      "classDays": ["Monday", "Wednesday"],
      "startTime": "10:00",
      "endTime": "11:30",
      "hourlyFee": 500,
      "totalCreditHours": 40
    }
  ]
}
```

### 5. Add Course (Teachers)
```
POST /api/teacher/courses
```
**Request Body:**
```json
{
  "title": "Advanced Physics",
  "description": "Learn advanced concepts",
  "subject": "Physics",
  "classLevel": "Intermediate",
  "startDate": "2025-01-15",
  "endDate": "2025-03-15",
  "classDays": ["Monday", "Wednesday"],
  "startTime": "10:00",
  "endTime": "11:30",
  "hourlyFee": 500,
  "totalCreditHours": 40
}
```

### 6. Delete Course (Teachers)
```
DELETE /api/teacher/courses/:courseId
```

---

## 🔧 Complete Backend Implementation

Here's a complete implementation for all course-related endpoints:

```javascript
// routes/courses.js

const express = require('express');
const router = express.Router();
const TeacherCourses = require('../models/TeacherCourses');
const Enrollment = require('../models/Enrollment'); // You'll need this model
const { protect } = require('../middleware/auth');

// ==========================================
// PUBLIC/STUDENT ENDPOINTS
// ==========================================

// @route   GET /api/courses
// @desc    Get all courses (for browsing)
// @access  Private
router.get('/courses', protect, async (req, res) => {
  try {
    const courses = await TeacherCourses.find()
      .populate('teacher', 'fullName email avgRating experienceYears profilePicUrl')
      .sort({ createdAt: -1 });

    // Add student count to each course
    const coursesWithCount = await Promise.all(
      courses.map(async (course) => {
        const count = await Enrollment.countDocuments({ course: course._id });
        return {
          ...course.toObject(),
          studentCount: count
        };
      })
    );

    res.status(200).json({
      success: true,
      courses: coursesWithCount
    });
  } catch (error) {
    console.error('Error fetching courses:', error);
    res.status(500).json({
      success: false,
      message: 'Server error fetching courses'
    });
  }
});

// @route   POST /api/student/courses/:courseId/enroll
// @desc    Enroll student in a course
// @access  Private (Student only)
router.post('/student/courses/:courseId/enroll', protect, async (req, res) => {
  try {
    const { courseId } = req.params;
    const studentId = req.user._id;

    // Check if course exists
    const course = await TeacherCourses.findById(courseId);
    if (!course) {
      return res.status(404).json({
        success: false,
        message: 'Course not found'
      });
    }

    // Check if already enrolled
    const existingEnrollment = await Enrollment.findOne({
      student: studentId,
      course: courseId
    });

    if (existingEnrollment) {
      return res.status(400).json({
        success: false,
        message: 'Already enrolled in this course'
      });
    }

    // Create enrollment
    const enrollment = await Enrollment.create({
      student: studentId,
      course: courseId
    });

    res.status(201).json({
      success: true,
      enrollment: enrollment
    });
  } catch (error) {
    console.error('Error enrolling in course:', error);
    res.status(500).json({
      success: false,
      message: 'Server error enrolling in course'
    });
  }
});

// @route   GET /api/student/my/enrollments
// @desc    Get student's enrolled courses
// @access  Private (Student only)
router.get('/student/my/enrollments', protect, async (req, res) => {
  try {
    const studentId = req.user._id;

    const enrollments = await Enrollment.find({ student: studentId })
      .populate({
        path: 'course',
        populate: {
          path: 'teacher',
          select: 'fullName email'
        }
      })
      .sort({ createdAt: -1 });

    res.status(200).json({
      success: true,
      enrollments: enrollments
    });
  } catch (error) {
    console.error('Error fetching enrollments:', error);
    res.status(500).json({
      success: false,
      message: 'Server error fetching enrollments'
    });
  }
});

// ==========================================
// TEACHER ENDPOINTS
// ==========================================

// @route   GET /api/teacher/my-courses
// @desc    Get teacher's courses
// @access  Private (Teacher only)
router.get('/teacher/my-courses', protect, async (req, res) => {
  try {
    const teacherId = req.user._id;

    const courses = await TeacherCourses.find({ teacher: teacherId })
      .sort({ createdAt: -1 });

    res.status(200).json({
      success: true,
      courses: courses
    });
  } catch (error) {
    console.error('Error fetching teacher courses:', error);
    res.status(500).json({
      success: false,
      message: 'Server error fetching courses'
    });
  }
});

// @route   POST /api/teacher/courses
// @desc    Create a new course
// @access  Private (Teacher only)
router.post('/teacher/courses', protect, async (req, res) => {
  try {
    const teacherId = req.user._id;

    const course = await TeacherCourses.create({
      teacher: teacherId,
      ...req.body
    });

    res.status(201).json({
      success: true,
      course: course
    });
  } catch (error) {
    console.error('Error creating course:', error);
    res.status(500).json({
      success: false,
      message: 'Server error creating course'
    });
  }
});

// @route   DELETE /api/teacher/courses/:courseId
// @desc    Delete a course
// @access  Private (Teacher only)
router.delete('/teacher/courses/:courseId', protect, async (req, res) => {
  try {
    const { courseId } = req.params;
    const teacherId = req.user._id;

    const course = await TeacherCourses.findOne({
      _id: courseId,
      teacher: teacherId
    });

    if (!course) {
      return res.status(404).json({
        success: false,
        message: 'Course not found or unauthorized'
      });
    }

    await course.remove();

    res.status(200).json({
      success: true,
      message: 'Course deleted successfully'
    });
  } catch (error) {
    console.error('Error deleting course:', error);
    res.status(500).json({
      success: false,
      message: 'Server error deleting course'
    });
  }
});

module.exports = router;
```

---

## 📦 Enrollment Model

You'll need an Enrollment model if you don't have one:

```javascript
// models/Enrollment.js

const mongoose = require('mongoose');

const enrollmentSchema = new mongoose.Schema({
  student: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  course: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'TeacherCourses',
    required: true
  },
  enrolledAt: {
    type: Date,
    default: Date.now
  },
  status: {
    type: String,
    enum: ['active', 'completed', 'cancelled'],
    default: 'active'
  }
}, {
  timestamps: true
});

// Ensure a student can't enroll in same course twice
enrollmentSchema.index({ student: 1, course: 1 }, { unique: true });

module.exports = mongoose.model('Enrollment', enrollmentSchema);
```

---

## 🔌 Register Routes in Server

In your `server.js` or `app.js`:

```javascript
// Import routes
const courseRoutes = require('./routes/courses');

// Use routes
app.use('/api', courseRoutes);

// This will make available:
// - GET /api/courses
// - POST /api/student/courses/:id/enroll
// - GET /api/student/my/enrollments
// - GET /api/teacher/my-courses
// - POST /api/teacher/courses
// - DELETE /api/teacher/courses/:id
```

---

## ✅ Testing Your Backend

### Test with cURL:

```bash
# Get all courses
curl -H "Authorization: Bearer YOUR_TOKEN" \
  http://localhost:8080/api/courses

# Enroll in course
curl -X POST \
  -H "Authorization: Bearer YOUR_TOKEN" \
  http://localhost:8080/api/student/courses/COURSE_ID/enroll

# Get my enrollments
curl -H "Authorization: Bearer YOUR_TOKEN" \
  http://localhost:8080/api/student/my/enrollments
```

---

## 🎯 Quick Fix Steps

1. **Create the routes file** (if you don't have one):
   ```bash
   touch routes/courses.js
   ```

2. **Copy the complete implementation** above into `routes/courses.js`

3. **Create Enrollment model** (if you don't have it):
   ```bash
   touch models/Enrollment.js
   ```

4. **Register routes** in your `server.js`:
   ```javascript
   const courseRoutes = require('./routes/courses');
   app.use('/api', courseRoutes);
   ```

5. **Restart your backend**:
   ```bash
   npm start
   ```

6. **Test the endpoint**:
   ```bash
   curl http://localhost:8080/api/courses
   ```

---

## 📝 Summary

### What You Need to Add to Backend:

1. ✅ `GET /api/courses` - List all courses
2. ✅ `POST /api/student/courses/:id/enroll` - Enroll student
3. ✅ `GET /api/student/my/enrollments` - Get enrollments
4. ✅ Enrollment model (if not exists)

### Flutter App Changes:

✅ Already updated to use `/api/courses` endpoint

---

**After implementing these endpoints, restart both backend and Flutter app, and the error will be fixed!** 🚀

