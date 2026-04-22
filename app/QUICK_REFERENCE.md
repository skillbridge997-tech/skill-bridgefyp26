# 🚀 Quick Reference - Online Mode

## Current Status: ✅ ONLINE MODE ACTIVE

---

## 🔧 Configuration

```dart
// lib/utils/constants.dart
const kApiBaseUrl = 'http://192.168.1.9:8080';  // ✅ Updated to correct IP
const kBypassApiMode = false;  // ✅ Online mode
```

**Note:** 
- For **Physical Device**: Use `http://192.168.1.9:8080` (same WiFi)
- For **Android Emulator**: Use `http://10.0.2.2:8080`
- For **iOS Simulator**: Use `http://localhost:8080`

---

## 📡 How to Test

### 1. Start Backend
```bash
npm start  # or your backend start command
```

### 2. Run Flutter App
```bash
flutter run
```

### 3. Test Login
- Email: (your registered email)
- Password: (your password)

---

## 🔄 Switch Modes

### To Offline Mode:
```dart
const kBypassApiMode = true;
```

### To Online Mode:
```dart
const kBypassApiMode = false;
```

---

## 🆘 Quick Troubleshooting

| Issue | Solution |
|-------|----------|
| Connection Failed | Check backend is running |
| 404 Error | Verify backend routes |
| 401 Unauthorized | Check credentials |
| Network Error | Verify IP address |

---

## 📝 API Test URLs

```bash
# Test login
curl -X POST http://192.168.1.9:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@test.com","password":"password"}'

# Test register
curl -X POST http://192.168.1.9:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"name":"Test","email":"test@test.com","password":"password","role":"student"}'
```

---

## ✅ Ready to Use!

Your app is now in **online mode** and will make real API calls to:
`http://192.168.1.9:8080` ✅ (Updated - Fixed Timeout Issue)

---

**Full docs:** `ONLINE_MODE_ACTIVATED.md`

