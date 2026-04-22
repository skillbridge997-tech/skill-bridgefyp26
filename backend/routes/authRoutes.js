const express = require('express');
const router = express.Router();
const { register, login, verifyOTP, resendOTP, getCurrentUser } = require('../controllers/authController');
const authMiddleware = require('../middlewares/authMiddleware');

// Registration with OTP
router.post('/register', register);       // Step 1: Register & send OTP
router.post('/verify-otp', verifyOTP);    // Step 2: Verify OTP & complete registration
router.post('/resend-otp', resendOTP);    // Resend OTP if expired

// Login
router.post('/login', login);

// Get current user data (for pull-to-refresh / dashboard)
router.get('/me', authMiddleware, getCurrentUser);

module.exports = router;
