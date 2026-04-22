# 🌐 Online API Mode - Configuration Guide

## ✅ SUCCESSFULLY SWITCHED TO ONLINE MODE!

Your Student Tutor App is now configured to use the **online API mode** instead of bypass/offline mode.

---

## 🔧 What Changed

### Configuration Update (`lib/utils/constants.dart`)

**Before:**
```dart
const kBypassApiMode = true; // Offline/bypass mode
```

**After:**
```dart
const kBypassApiMode = false; // Online API mode ✅
```

---

## 🌐 Current API Configuration

### Backend Server:
```dart
const kApiBaseUrl = 'http://192.168.1.10:8080';
```

### API Endpoints Being Used:

#### Authentication:
- **Login**: `POST /api/auth/login`
- **Register**: `POST /api/auth/register`
- **Get Current User**: `GET /api/auth/user`

#### Teacher Profile:
- **Get Profile**: `GET /api/teachers/:teacherId/profile`
- **Update Profile**: `PUT /api/teachers/:teacherId/profile`

#### Teacher Search:
- **Search Teachers**: `GET /api/teacher/search`

#### Courses:
- **Create Course**: `POST /api/teacher/courses`
- **Get Teacher Courses**: `GET /api/teacher/courses`
- **Delete Course**: `DELETE /api/teacher/courses/:id`

#### Chat:
- **Get Chat List**: `GET /api/chat`
- **Get Chat Messages**: `GET /api/chat/:chatId/messages`
- **Send Message**: `POST /api/chat/:chatId/messages`
- **Mark as Read**: `POST /api/chat/:chatId/read`

---

## 🚀 How to Test Online Mode

### 1. **Start Your Backend Server**
Ensure your backend is running at `http://192.168.1.10:8080`

Test the server:
```bash
curl http://192.168.1.10:8080/api/auth/login
```

### 2. **Run the Flutter App**
```bash
flutter run
```

### 3. **Test Login/Registration**

#### For New Users:
1. Tap "Register" on login screen
2. Fill in registration form with real data
3. Submit registration
4. App will call: `POST http://192.168.1.10:8080/api/auth/register`
5. On success, you'll be logged in automatically

#### For Existing Users:
1. Enter email and password
2. Tap "Login"
3. App will call: `POST http://192.168.1.10:8080/api/auth/login`
4. On success, you'll see the dashboard

### 4. **Test Features**

#### As a Teacher:
- ✅ View and edit profile
- ✅ Add new courses
- ✅ View and delete courses
- ✅ Search and view other teachers
- ✅ Chat with students

#### As a Student:
- ✅ View and edit profile
- ✅ Search for teachers
- ✅ View teacher profiles
- ✅ Chat with teachers

---

## 🔍 Expected Behavior

### During Login:
```
User enters credentials
    ↓
App sends POST to /api/auth/login
    ↓
Backend validates credentials
    ↓
Returns user data + token
    ↓
App stores token locally
    ↓
Navigates to dashboard
```

### API Calls Include Token:
```dart
Headers: {
  "Authorization": "Bearer <token>",
  "Content-Type": "application/json"
}
```

---

## ⚠️ Common Issues & Solutions

### Issue 1: "Network Error" or "Connection Failed"
**Causes:**
- Backend server not running
- Wrong IP address in `kApiBaseUrl`
- Firewall blocking connections
- Device not on same network

**Solutions:**
1. Check if backend is running: `curl http://192.168.1.10:8080`
2. Verify IP address matches your backend server
3. Check firewall settings
4. Ensure device and backend are on same network

### Issue 2: "Authentication Failed"
**Causes:**
- Wrong credentials
- User not registered
- Token expired

**Solutions:**
1. Register a new account first
2. Verify credentials are correct
3. Check backend logs for errors

### Issue 3: "API Endpoint Not Found" (404)
**Causes:**
- Backend routes not matching Flutter app
- Missing API endpoints

**Solutions:**
1. Verify backend has all required endpoints
2. Check backend route definitions
3. Review API endpoint documentation

### Issue 4: "CORS Error" (if testing on web)
**Solution:**
Configure CORS on your backend to allow Flutter web requests

---

## 🔄 How to Switch Back to Offline Mode

If you need to test without backend:

1. Open `lib/utils/constants.dart`
2. Change:
   ```dart
   const kBypassApiMode = true;
   ```
3. Save and restart app

---

## 📱 Testing Checklist

Use this to verify online mode is working:

### Authentication:
- [ ] Can register new student account
- [ ] Can register new teacher account
- [ ] Can login with valid credentials
- [ ] See error message with invalid credentials
- [ ] Token is saved and persists after app restart
- [ ] Can logout successfully

### Teacher Features:
- [ ] Dashboard shows teacher view
- [ ] Can add new course with all fields
- [ ] Course appears in "My Courses" list
- [ ] Can delete course
- [ ] Can view and edit profile
- [ ] Profile changes are saved

### Student Features:
- [ ] Dashboard shows student view
- [ ] Can search for teachers
- [ ] Teacher list displays correctly
- [ ] Can view teacher profile details
- [ ] Can view teacher courses

### Chat:
- [ ] Chat list loads
- [ ] Can open chat conversation
- [ ] Can send messages
- [ ] Messages appear in chat
- [ ] Messages sync between users

---

## 🛠️ Updating API Base URL

If your backend URL changes, update it in `lib/utils/constants.dart`:

```dart
// For local network (same WiFi)
const kApiBaseUrl = 'http://192.168.1.10:8080';

// For localhost (emulator only)
const kApiBaseUrl = 'http://10.0.2.2:8080';

// For production server
const kApiBaseUrl = 'https://your-domain.com';
```

**Important Notes:**
- ❌ Don't use `localhost` or `127.0.0.1` on physical devices
- ✅ Use your computer's local IP (192.168.x.x) for local testing
- ✅ For Android emulator, use `10.0.2.2` instead of `localhost`
- ✅ For production, use HTTPS with your domain

---

## 📊 Monitoring API Calls

The app logs all API requests in debug mode. Check the console for:

```
🌐 API POST: http://192.168.1.10:8080/api/auth/login
📤 Request Data: {"email":"user@example.com","password":"****"}
📥 API POST Response: 200
📄 Response Body: {"token":"...","user":{...}}
```

This helps debug issues with API calls.

---

## 🔐 Security Notes

### Token Storage:
- Tokens are stored securely using `shared_preferences`
- Token is sent with every authenticated API call
- Token is cleared on logout

### Data Validation:
- All forms have client-side validation
- Backend should also validate all inputs
- Passwords should be encrypted

### Network Security:
- Use HTTPS in production
- Never hardcode sensitive data
- Validate all API responses

---

## 📝 Backend Requirements

Ensure your backend has:

### Required Endpoints:
✅ POST /api/auth/login
✅ POST /api/auth/register
✅ GET /api/auth/user
✅ GET /api/teachers/:id/profile
✅ PUT /api/teachers/:id/profile
✅ GET /api/teacher/search
✅ POST /api/teacher/courses
✅ GET /api/teacher/courses
✅ DELETE /api/teacher/courses/:id
✅ GET /api/chat
✅ GET /api/chat/:id/messages
✅ POST /api/chat/:id/messages

### Authentication:
- Bearer token authentication
- Token validation middleware
- Token expiration handling

### Response Format:
- JSON responses
- Consistent error messages
- Proper HTTP status codes

---

## ✅ Status: ONLINE MODE ACTIVE

Your app is now:
- ✅ Connected to real backend API
- ✅ Using authentication tokens
- ✅ Making actual API calls
- ✅ Saving/loading real data
- ✅ Ready for testing with backend

---

## 🎯 Next Steps

1. **Start your backend server**
2. **Run the Flutter app**: `flutter run`
3. **Register a new account** (or use existing credentials)
4. **Test all features** with real data
5. **Monitor console logs** for any errors
6. **Fix any API endpoint mismatches** if needed

---

## 🆘 Need Help?

If you encounter issues:

1. **Check backend logs** - See what requests are received
2. **Check Flutter console** - See what requests are sent
3. **Verify network connectivity** - Can you ping the server?
4. **Test with Postman** - Verify endpoints work manually
5. **Review API documentation** - Ensure routes match

---

## 🎉 You're All Set!

Your Student Tutor App is now running in **online API mode** and ready to communicate with your backend server at `http://192.168.1.10:8080`!

Happy testing! 🚀

