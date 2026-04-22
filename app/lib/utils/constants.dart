import 'package:flutter/material.dart';

// === COLORS ===
const kPrimaryColor = Color(0xFF007BFF); // A nice blue
const kSecondaryColor = Color(0xFF00C6B5); // A nice teal
const kAccentColor = Color(0xFF673AB7); // Purple accent
const kBackgroundColor = Color(0xFFF8F9FA); // Off-white
const kTextColor = Color(0xFF343A40);
const kTextLightColor = Color(0xFF6C757D);
const kErrorColor = Color(0xFFDC3545);
const kRatingColor = Color(0xFFFFC107); // Amber color for ratings

// === API ===
// Backend server accessible via local network
// Use your machine's actual IP address (found using 'ipconfig')
// For Android Emulator: use 'http://10.0.2.2:8080'
// For Physical Device on same WiFi: use 'http://192.168.1.11:8080'  <-- UPDATED
// Previously set to the VirtualBox/other adapter IP; changed to Wi‑Fi IPv4 from your ipconfig
const kApiBaseUrl = 'http://10.178.176.91:8080';

// === BYPASS MODE ===
// Set this to false when your API is ready to use real authentication
// Set this to true for local testing without API
const kBypassApiMode = false; // Set to false for online API mode

// === EMAIL OTP VERIFICATION ===
// Email OTP is now used for registration verification (sent to user's email)
// OTP expires in 10 minutes as configured on backend
const int kOtpExpirySeconds = 600; // 10 minutes
const int kOtpResendCooldownSeconds = 60; // 60 seconds before resend is allowed

// === STYLING ===
const double kDefaultPadding = 16.0;
const double kDefaultBorderRadius = 12.0;

// === SUBJECTS LIST ===
// This will be used in the registration forms
final List<String> kSubjectList = [
  // Pakistan 9-12
  'Math',
  'Physics',
  'Chemistry',
  'Biology',
  'English',
  'Urdu',
  'Islamiyat',
  'Pak Studies',
  'Computer Science',
  // O-Level
  'O-Level Math',
  'O-Level Physics',
  'O-Level Chemistry',
  'O-Level Biology',
  'O-Level English',
  'O-Level Urdu',
  'O-Level Computer Science',
  'O-Level Economics',
  'O-Level Accounting',
  'O-Level Business Studies',
  'O-Level Psychology',
  // A-Level
  'A-Level Math',
  'A-Level Physics',
  'A-Level Chemistry',
  'A-Level Biology',
  'A-Level English',
  'A-Level Urdu',
  'A-Level Computer Science',
  'A-Level Economics',
  'A-Level Accounting',
  'A-Level Business Studies',
  'A-Level Psychology',
  'A-Level Sociology',
  'A-Level Global Perspectives',
];

// === TUTOR PROFILE DUMMY DATA ===
// Used for tutor profile display in bypass mode
const double kRating = 4.5;
const int kReviewCount = 24;
