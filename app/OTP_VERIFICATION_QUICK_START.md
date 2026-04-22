# OTP Verification - Quick Start Guide

## 🚀 Quick Setup (5 Minutes)

### Step 1: Install Dependencies
```bash
cd C:\Users\LENOVO\Desktop\Flutter\student_tutor_app
flutter pub get
```

### Step 2: Backend Requirements

Your backend must implement these two endpoints:

#### 1. Registration (Modified to send OTP)
```
POST /api/auth/register
```

**Response** (NO TOKEN - just send OTP):
```json
{
  "success": true,
  "message": "Verification code sent to your email",
  "email": "user@example.com"
}
```

#### 2. Verify OTP (New Endpoint)
```
POST /api/auth/verify-otp
```

**Request**:
```json
{
  "email": "user@example.com",
  "otp": "123456",
  "parentEmail": "parent@example.com",  // Only for students
  "parentName": "Parent Name"            // Only for students
}
```

**Response** (NOW return token and user):
```json
{
  "success": true,
  "message": "Email verified successfully",
  "data": {
    "token": "jwt_token_here",
    "userId": "507f1f77bcf86cd799439011",
    "fullName": "User Name",
    "email": "user@example.com",
    "category": "teacher",
    // ... all user fields
  }
}
```

### Step 3: Test the Flow

1. **Run the app**:
   ```bash
   flutter run
   ```

2. **Navigate to Registration**:
   - Click "Create Account"
   - Choose Student or Tutor
   - Fill in all required fields
   - Click "Register"

3. **OTP Verification Screen**:
   - Check your email for 6-digit OTP
   - Enter the OTP
   - Click "Verify Email"
   - You'll be logged in and taken to dashboard

---

## 📁 Files Modified/Created

### ✅ Created Files
- `lib/screens/register/otp_verification_screen.dart` - OTP input screen

### ✅ Modified Files
- `lib/providers/registration_provider.dart` - Stores registration data
- `lib/providers/auth_provider.dart` - Added `verifyOtp()` method
- `lib/services/auth_service.dart` - Updated API calls
- `lib/screens/register/widgets/tutor_form.dart` - Navigate to OTP screen
- `lib/screens/register/widgets/student_form.dart` - Navigate to OTP screen
- `pubspec.yaml` - Added pinput & flutter_secure_storage

### 📄 Documentation
- `OTP_VERIFICATION_IMPLEMENTATION.md` - Full documentation
- `OTP_VERIFICATION_QUICK_START.md` - This file

---

## 🎯 How It Works (30 seconds)

**OLD FLOW**:
```
Register → Get Token → Login → Dashboard
```

**NEW FLOW**:
```
Register → Get OTP Email → Enter OTP → Verify → Get Token → Login → Dashboard
```

---

## 🔧 Configuration

### OTP Expiry Time
Default: 10 minutes

To change, edit `lib/screens/register/otp_verification_screen.dart`:
```dart
int _expiryCountdown = 600; // Change 600 to desired seconds
```

### Resend Cooldown
Default: 60 seconds

To change, edit `lib/screens/register/otp_verification_screen.dart`:
```dart
int _resendCountdown = 60; // Change 60 to desired seconds
```

---

## 🐛 Troubleshooting

### Problem: IDE shows pinput import error
**Solution**: 
```bash
flutter clean
flutter pub get
# Restart your IDE
```

### Problem: No email received
**Check**:
- Backend email service is configured
- Check spam folder
- Verify backend logs for errors

### Problem: OTP verification fails
**Check**:
- OTP is correct (case-sensitive if letters)
- OTP hasn't expired (10 min default)
- Backend `/api/auth/verify-otp` endpoint exists
- Network connection is stable

### Problem: Can't resend OTP
**Wait**: 60 seconds cooldown between resends

---

## ✅ Verification Checklist

Before testing:
- [ ] Backend `/api/auth/register` sends OTP (no token)
- [ ] Backend `/api/auth/verify-otp` exists
- [ ] Email service configured on backend
- [ ] `flutter pub get` completed successfully
- [ ] App builds without errors

During testing:
- [ ] Registration form submits successfully
- [ ] OTP email received
- [ ] OTP screen displays with correct email
- [ ] Timers count down properly
- [ ] Can enter 6 digits
- [ ] Valid OTP logs in user
- [ ] Invalid OTP shows error
- [ ] Resend button works after 60s

---

## 📞 Need Help?

Check the full documentation:
- `OTP_VERIFICATION_IMPLEMENTATION.md` - Complete implementation guide

---

## 🎉 You're Done!

Your app now has a secure two-step email verification system!

**Next Steps**:
1. Test thoroughly with different scenarios
2. Handle edge cases (network errors, etc.)
3. Consider adding phone OTP in the future
4. Monitor verification success rate in production

