const User = require('../models/User');
const Course = require('../models/Course');
const Enrollment = require('../models/Enrollment');
const Rating = require('../models/Rating');
const OTP = require('../models/OTP');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { ERROR, SUCCESS, EMAIL_TEMPLATES } = require('../constants/messages');
const { STATUS, CATEGORY } = require('../constants/enums');
const { createdResponse, errorResponse, successResponse } = require('../utils/response');
const { sendEmail, sendOTPEmail, sendParentWelcomeEmail, generateOTP } = require('../utils/emailService');

// Helper function to get teacher dashboard data
const getTeacherDashboardData = async (teacherId) => {
  // 1. Get average rating
  const ratings = await Rating.find({ teacher: teacherId });
  const totalRatings = ratings.length;
  const averageRating = totalRatings > 0
    ? Number((ratings.reduce((sum, r) => sum + r.rating, 0) / totalRatings).toFixed(1))
    : 0;

  // 2. Get all courses by this teacher
  const courses = await Course.find({ teacher: teacherId }).lean();
  const courseIds = courses.map(c => c._id);

  // 3. Get total enrolled students (unique)
  const enrollments = await Enrollment.find({ course: { $in: courseIds } });
  const uniqueStudentIds = [...new Set(enrollments.map(e => e.student.toString()))];
  const totalStudents = uniqueStudentIds.length;

  // 4. Get today's sessions
  const today = new Date();
  const dayNames = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
  const todayName = dayNames[today.getDay()];
  
  const todaysSessions = courses.filter(course => {
    const startDate = new Date(course.startDate);
    const endDate = new Date(course.endDate);
    const isActive = today >= startDate && today <= endDate;
    const hasClassToday = course.classDays && course.classDays.includes(todayName);
    return isActive && hasClassToday;
  });

  // 5. Current month earnings
  const currentMonth = today.getMonth();
  const currentYear = today.getFullYear();
  const startOfMonth = new Date(currentYear, currentMonth, 1);
  const endOfMonth = new Date(currentYear, currentMonth + 1, 0, 23, 59, 59);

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

  return {
    averageRating,
    totalRatings,
    totalStudents,
    totalCourses: courses.length,
    todaysSessions: todaysSessions.length,
    currentMonthEarning
  };
};

exports.register = async (req, res, next) => {
  const isOTPEnabled = process.env.ENABLE_OTP_VERIFICATION === 'true';
  console.log(`Auth routes loaded register - ${isOTPEnabled ? 'OTP flow' : 'Simple flow'}`);
  
  try {
    console.log('📥 Registration Request Body:', JSON.stringify(req.body));
    const {
      fullName, email, password, category, board, classes, subjects, mode,
      address, cityArea, qualification, parentEmail, parentName, phone,
      hourlyFee, offlineFee, onlineFee, packageFee, creditHours, experienceYears, about, image
    } = req.body;

    // Validate required fields
    if (!fullName || !email || !password || !category)
      return errorResponse(res, 'Missing required fields (fullName, email, password, category)', 400);

    if (category === CATEGORY.TEACHER && !qualification)
      return errorResponse(res, 'Qualification is required for teacher', 400);

    // Check if user already exists
    const existingUser = await User.findOne({ email });
    if (existingUser) return errorResponse(res, 'User already exists with this email', 409);

    // Hash password
    const hashedPassword = await bcrypt.hash(password, 10);

    // ========== OTP FLOW ==========
    if (isOTPEnabled) {
      // Clear any existing OTPs for this email
      await OTP.deleteMany({ email });

      // Generate OTP
      const otp = generateOTP();
      console.log(`📧 Generated OTP for ${email}: ${otp}`);

      // Store OTP with user data (expires in 10 minutes)
      console.log(`📝 Storing user data for OTP verification. Parent Email: ${parentEmail || 'None'}`);
      const otpDoc = new OTP({
        email,
        otp,
        userData: {
          fullName, email, password: hashedPassword, category, phone,
          board, classes, subjects, mode, address, cityArea,
          qualification: category === CATEGORY.TEACHER ? qualification : undefined,
          hourlyFee: category === CATEGORY.TEACHER ? hourlyFee : undefined,
          offlineFee: category === CATEGORY.TEACHER ? offlineFee : undefined,
          onlineFee: category === CATEGORY.TEACHER ? onlineFee : undefined,
          packageFee: category === CATEGORY.TEACHER ? packageFee : undefined,
          creditHours: category === CATEGORY.TEACHER ? creditHours : undefined,
          experienceYears: category === CATEGORY.TEACHER ? experienceYears : undefined,
          about: category === CATEGORY.TEACHER ? about : undefined,
          image,
          parentEmail: category === CATEGORY.STUDENT ? parentEmail : undefined,
          parentName: category === CATEGORY.STUDENT ? parentName : undefined
        }
      });
      await otpDoc.save();

      // Send OTP email
      const emailResult = await sendOTPEmail(email, otp, fullName);
      
      if (!emailResult.success && !emailResult.skipped) {
        return errorResponse(res, 'Failed to send OTP email. Please try again.', 500);
      }

      console.log(`ℹ️ Note: Parent email (${parentEmail}) will only be sent AFTER OTP verification.`);

      const responseData = { 
        email,
        message: 'OTP sent to your email. Please verify to complete registration. Parent email will be sent after verification.',
        expiresIn: '10 minutes'
      };

      // Include OTP in response only in development mode when email is disabled
      if (process.env.DISABLE_EMAIL === 'true' && process.env.NODE_ENV === 'development') {
        responseData.otp = otp;
        responseData.note = 'OTP included because email is disabled (dev mode)';
      }

      return successResponse(res, SUCCESS.OTP_SENT, responseData);
    }

    // ========== SIMPLE FLOW (No OTP) ==========
    const newUser = new User({
      fullName, email, password: hashedPassword, category, phone,
      board, classes, subjects, mode, address, cityArea,
      qualification: category === CATEGORY.TEACHER ? qualification : undefined,
      hourlyFee: category === CATEGORY.TEACHER ? hourlyFee : undefined,
      offlineFee: category === CATEGORY.TEACHER ? offlineFee : undefined,
      onlineFee: category === CATEGORY.TEACHER ? onlineFee : undefined,
      packageFee: category === CATEGORY.TEACHER ? packageFee : undefined,
      creditHours: category === CATEGORY.TEACHER ? creditHours : undefined,
      experienceYears: category === CATEGORY.TEACHER ? experienceYears : undefined,
      about: category === CATEGORY.TEACHER ? about : undefined,
      image,
      status: STATUS.ACTIVE
    });

    await newUser.save();

    // Handle parent creation for students
    if (category === CATEGORY.STUDENT && parentEmail && parentName) {
      console.log(`👨‍👦 Attempting to link/create parent for student ${email}. Parent: ${parentEmail}`);
      let parentAccount = await User.findOne({ email: parentEmail });
      let parentPasswordPlain;

      if (!parentAccount) {
        console.log(`🆕 Creating new parent account for ${parentEmail}`);
        parentPasswordPlain = Math.random().toString(36).slice(-8);
        const hashedParentPassword = await bcrypt.hash(parentPasswordPlain, 10);

        parentAccount = new User({
          fullName: parentName,
          email: parentEmail,
          password: hashedParentPassword,
          category: CATEGORY.PARENT,
          status: STATUS.ACTIVE,
          children: [newUser._id]
        });

        await parentAccount.save();

        // Send parent account email
        console.log(`📧 Sending parent account email to ${parentEmail.trim()}...`);
        const emailResult = await sendParentWelcomeEmail(
          parentEmail.trim(), 
          parentName.trim(), 
          fullName.trim(), 
          parentPasswordPlain
        );
        console.log(`📧 Email send result: ${JSON.stringify(emailResult)}`);
      } else {
        console.log(`✅ Parent account already exists for ${parentEmail}. Linking student.`);
        // Parent exists, just add the new student to children if not already there
        if (!parentAccount.children.includes(newUser._id)) {
          parentAccount.children.push(newUser._id);
          await parentAccount.save();
        }
      }

      newUser.parentOf = parentAccount._id;
      await newUser.save();
      console.log(`🔗 Student ${email} linked to parent ${parentEmail}`);
    }

    // Generate JWT token
    const payload = { id: newUser._id, email: newUser.email, category: newUser.category };
    const token = jwt.sign(payload, process.env.JWT_SECRET, {
      expiresIn: process.env.JWT_EXPIRES_IN
    });

    // Build response
    const successMessage = category === CATEGORY.TEACHER 
      ? SUCCESS.TEACHER_REGISTERED 
      : category === CATEGORY.PARENT 
      ? SUCCESS.PARENT_REGISTERED 
      : SUCCESS.STUDENT_REGISTERED;

    const responseData = {
      userId: newUser._id,
      fullName: newUser.fullName,
      phone: newUser.phone,
      email: newUser.email,
      category: newUser.category,
      board: newUser.board,
      classes: newUser.classes,
      subjects: newUser.subjects,
      mode: newUser.mode,
      address: newUser.address,
      cityArea: newUser.cityArea,
      status: newUser.status,
      image: newUser.image,
      token: token
    };

    if (category === CATEGORY.TEACHER) {
      responseData.qualification = newUser.qualification;
      responseData.hourlyFee = newUser.hourlyFee;
      responseData.creditHours = newUser.creditHours;
      responseData.experienceYears = newUser.experienceYears;
      responseData.about = newUser.about;
    }

    return createdResponse(res, successMessage, responseData);

  } catch (err) {
    console.error('Register error:', err);
    next(err);
  }
};

// Verify OTP and complete registration (kept for future use)
exports.verifyOTP = async (req, res, next) => {
  console.log("Auth routes loaded verifyOTP");
  try {
    const { email, otp } = req.body;

    if (!email || !otp)
      return errorResponse(res, 'Email and OTP are required', 400);

    // Find OTP document
    const otpDoc = await OTP.findOne({ email, otp });
    
    if (!otpDoc) {
      return errorResponse(res, ERROR.INVALID_OTP, 400);
    }

    const userData = otpDoc.userData;
    console.log('📝 Stored UserData for verification:', JSON.stringify(userData));

    // Create the user
    const newUser = new User({
      fullName: userData.fullName,
      email: userData.email,
      password: userData.password, // Already hashed
      category: userData.category,
      phone: userData.phone,
      board: userData.board,
      classes: userData.classes,
      subjects: userData.subjects,
      mode: userData.mode,
      address: userData.address,
      cityArea: userData.cityArea,
      qualification: userData.qualification,
      hourlyFee: userData.hourlyFee,
      offlineFee: userData.offlineFee,
      onlineFee: userData.onlineFee,
      packageFee: userData.packageFee,
      creditHours: userData.creditHours,
      experienceYears: userData.experienceYears,
      about: userData.about,
      image: userData.image,
      status: STATUS.ACTIVE
    });

    await newUser.save();

    // Handle parent creation for students
    if (userData.category === CATEGORY.STUDENT && userData.parentEmail && userData.parentName) {
      console.log(`👨‍👦 (OTP) Attempting to link/create parent for student ${userData.email}. Parent: ${userData.parentEmail}`);
      
      // Delay for 2 seconds to avoid SMTP rate limiting and let student save settle
      console.log('⏳ Waiting 2 seconds before sending parent email...');
      await new Promise(resolve => setTimeout(resolve, 2000));

      let parentAccount = await User.findOne({ email: userData.parentEmail.trim() });
      let parentPasswordPlain;

      if (!parentAccount) {
        console.log(`🆕 (OTP) Creating new parent account for ${userData.parentEmail}`);
        parentPasswordPlain = Math.random().toString(36).slice(-8);
        const hashedParentPassword = await bcrypt.hash(parentPasswordPlain, 10);

        parentAccount = new User({
          fullName: userData.parentName,
          email: userData.parentEmail.trim(),
          password: hashedParentPassword,
          category: CATEGORY.PARENT,
          status: STATUS.ACTIVE,
          children: [newUser._id]
        });

        await parentAccount.save();

        // Send parent account email
        console.log(`📧 (OTP) Sending parent account email to ${userData.parentEmail.trim()}...`);
        const emailResult = await sendParentWelcomeEmail(
          userData.parentEmail.trim(), 
          userData.parentName.trim(), 
          userData.fullName.trim(), 
          parentPasswordPlain
        );
        console.log(`📧 (OTP) Email send result: ${JSON.stringify(emailResult)}`);
      } else {
        console.log(`✅ (OTP) Parent account already exists for ${userData.parentEmail}. Linking student.`);
        // Parent exists, just add the new student to children if not already there
        if (!parentAccount.children.includes(newUser._id)) {
          parentAccount.children.push(newUser._id);
          await parentAccount.save();
        }
      }

      newUser.parentOf = parentAccount._id;
      await newUser.save();
      console.log(`🔗 (OTP) Student ${userData.email} linked to parent ${userData.parentEmail}`);
    }

    // Delete the OTP document
    await OTP.deleteOne({ _id: otpDoc._id });

    // Generate JWT token
    const payload = { id: newUser._id, email: newUser.email, category: newUser.category };
    const token = jwt.sign(payload, process.env.JWT_SECRET, {
      expiresIn: process.env.JWT_EXPIRES_IN
    });

    // Build response
    const successMessage = userData.category === CATEGORY.TEACHER 
      ? SUCCESS.TEACHER_REGISTERED 
      : userData.category === CATEGORY.PARENT 
      ? SUCCESS.PARENT_REGISTERED 
      : SUCCESS.STUDENT_REGISTERED;

    const responseData = {
      userId: newUser._id,
      fullName: newUser.fullName,
      phone: newUser.phone,
      email: newUser.email,
      category: newUser.category,
      board: newUser.board,
      classes: newUser.classes,
      subjects: newUser.subjects,
      mode: newUser.mode,
      address: newUser.address,
      cityArea: newUser.cityArea,
      status: newUser.status,
      image: newUser.image,
      token: token
    };

    if (userData.category === CATEGORY.TEACHER) {
      responseData.qualification = newUser.qualification;
      responseData.hourlyFee = newUser.hourlyFee;
      responseData.creditHours = newUser.creditHours;
      responseData.experienceYears = newUser.experienceYears;
      responseData.about = newUser.about;
    }

    return createdResponse(res, successMessage, responseData);

  } catch (err) {
    console.error('Verify OTP error:', err);
    next(err);
  }
};

// Resend OTP
exports.resendOTP = async (req, res, next) => {
  try {
    const { email } = req.body;

    if (!email)
      return errorResponse(res, 'Email is required', 400);

    // Find existing OTP document
    const existingOTP = await OTP.findOne({ email });
    
    if (!existingOTP) {
      return errorResponse(res, 'No pending registration found. Please register again.', 404);
    }

    // Generate new OTP
    const newOtp = generateOTP();
    console.log(`📧 Resent OTP for ${email}: ${newOtp}`);

    // Update OTP
    existingOTP.otp = newOtp;
    existingOTP.createdAt = new Date(); // Reset expiry
    await existingOTP.save();

    // Send new OTP email
    const emailResult = await sendOTPEmail(email, newOtp, existingOTP.userData.fullName);
    
    if (!emailResult.success && !emailResult.skipped) {
      return errorResponse(res, 'Failed to resend OTP email. Please try again.', 500);
    }

    const responseData = { 
      email,
      message: 'OTP resent to your email.',
      expiresIn: '10 minutes'
    };

    if (process.env.DISABLE_EMAIL === 'true' && process.env.NODE_ENV === 'development') {
      responseData.otp = newOtp;
    }

    return successResponse(res, 'OTP resent successfully', responseData);

  } catch (err) {
    console.error('Resend OTP error:', err);
    next(err);
  }
};



exports.login = async (req, res, next) => {
  console.log("Auth routes loaded login");

  try {
    const { email, emailOrPhone, phone, password } = req.body;
    const identifier = email || emailOrPhone || phone;
    if (!identifier || !password)
      return res.status(400).json({ success: false, message: ERROR.VALIDATION });

    // 🔍 Find user by email or phone and populate relations
    const user = await User.findOne({ $or: [{ email: identifier }, { phone: identifier }] })
      .populate('children', 'fullName email category phone')   // Parent → children
      .populate('parentOf', 'fullName email category phone');  // Student → parent

    if (!user)
      return res.status(401).json({ success: false, message: ERROR.INVALID_CREDENTIALS });

    if ([STATUS.BLOCKED, STATUS.SUSPENDED].includes(user.status))
      return res.status(403).json({ success: false, message: ERROR.STATUS(user.status) });

    // 🔐 Check password
    const isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch)
      return res.status(401).json({ success: false, message: ERROR.INVALID_CREDENTIALS });

    // 🎫 JWT token
    const payload = { id: user._id, email: user.email, category: user.category };
    const token = jwt.sign(payload, process.env.JWT_SECRET, {
      expiresIn: process.env.JWT_EXPIRES_IN
    });

    // 🎯 Build response based on category
    const baseUser = {
      userId: user._id,
      fullName: user.fullName,
      phone: user.phone,
      email: user.email,
      category: user.category,
      board: user.board,
      classes: user.classes,
      subjects: user.subjects,
      mode: user.mode,
      address: user.address,
      cityArea: user.cityArea,
      status: user.status,
      image: user.image,
      qualification: user.qualification,
    };

    // 👨‍🏫 If TEACHER → add teacher-specific fields + dashboard
    if (user.category === CATEGORY.TEACHER) {
      baseUser.hourlyFee = user.hourlyFee;
      baseUser.creditHours = user.creditHours;
      baseUser.experienceYears = user.experienceYears;
      baseUser.about = user.about;
      
      // Add dashboard data for teacher
      try {
        baseUser.dashboard = await getTeacherDashboardData(user._id);
      } catch (dashErr) {
        console.error('Dashboard fetch error:', dashErr);
        baseUser.dashboard = null;
      }
    }

    // 👨‍🎓 If STUDENT → add parent info
    if (user.category === CATEGORY.STUDENT) {
      baseUser.parentOf = user.parentOf;
    }

    // 👨‍👧 If PARENT → add children list
    if (user.category === CATEGORY.PARENT) {
      baseUser.children = user.children;
    }

    // Add token LAST
    baseUser.token = token;

    return res.status(200).json({
      success: true,
      message: SUCCESS.LOGIN_SUCCESS,
      data: baseUser
    });

  } catch (err) {
    next(err);
  }
};
// ✅ Get Current User (for pull-to-refresh / dashboard)
exports.getCurrentUser = async (req, res, next) => {
  try {
    const user = await User.findById(req.user._id)
      .select('-password')
      .populate('children', 'fullName email category phone')
      .populate('parentOf', 'fullName email category phone');

    if (!user) {
      return errorResponse(res, 'User not found', 404);
    }

    // Build response based on category (same as login)
    const baseUser = {
      userId: user._id,
      fullName: user.fullName,
      phone: user.phone,
      email: user.email,
      category: user.category,
      board: user.board,
      classes: user.classes,
      subjects: user.subjects,
      mode: user.mode,
      address: user.address,
      cityArea: user.cityArea,
      status: user.status,
      image: user.image,
      profilePicUrl: user.image,  // Alternative name for Flutter
      qualification: user.qualification,
    };

    // 👨‍🏫 If TEACHER → add teacher-specific fields + dashboard
    if (user.category === CATEGORY.TEACHER) {
      baseUser.hourlyFee = user.hourlyFee;
      baseUser.hourlyRate = user.hourlyFee;  // Alternative name
      baseUser.offlineFee = user.offlineFee;
      baseUser.onlineFee = user.onlineFee;
      baseUser.packageFee = user.packageFee;
      baseUser.creditHours = user.creditHours;
      baseUser.experienceYears = user.experienceYears;
      baseUser.experience = user.experienceYears;  // Alternative name
      baseUser.about = user.about;
      baseUser.bio = user.about;  // Alternative name
      baseUser.avgRating = user.avgRating;
      
      // Add dashboard data for teacher
      try {
        baseUser.dashboard = await getTeacherDashboardData(user._id);
      } catch (dashErr) {
        console.error('Dashboard fetch error:', dashErr);
        baseUser.dashboard = null;
      }
    }

    // 👨‍🎓 If STUDENT → add parent info
    if (user.category === CATEGORY.STUDENT) {
      baseUser.parentOf = user.parentOf;
    }

    // 👨‍👧 If PARENT → add children list
    if (user.category === CATEGORY.PARENT) {
      baseUser.children = user.children;
    }

    return successResponse(res, 'User data fetched successfully', baseUser);
  } catch (err) {
    next(err);
  }
};