# Teacher Search API - Implementation Guide

## ✅ Search API Integration Complete!

The teacher search functionality has been integrated with your backend API.

---

## API Endpoint

```
GET http://192.168.1.10:8080/api/teacher/search?cityArea=Karachi
```

### Query Parameters:
- `cityArea` - Filter by city/area name
- `board` - Filter by board (optional)
- `subject` - Filter by subject (optional)
- `mode` - Filter by mode (optional)
- `class` - Filter by class (optional)
- `page` - Page number (default: 1)
- `limit` - Results per page (default: 10)

---

## Response Format

Your backend returns:

```json
{
  "success": true,
  "message": "Teachers fetched successfully",
  "data": {
    "page": 1,
    "limit": 10,
    "total": 4,
    "teachers": [
      {
        "_id": "6917b7eeffa4b5aff94363a7",
        "fullName": "Ahsan Ahmed",
        "category": "teacher",
        "board": "cambridge",
        "classes": ["9", "10"],
        "subjects": ["Math", "Chemistry", "Physics"],
        "mode": "offline",
        "address": "Johar Town, Lahore",
        "cityArea": "Block G",
        "qualification": "BS Computer Science",
        "hourlyFee": 1500,
        "avgRating": 0,
        "totalRatings": 0
      },
      ...more teachers...
    ]
  }
}
```

---

## Files Created/Modified

### 1. ✅ Created `lib/services/teacher_search_service.dart`

**Purpose:** Service class for teacher search API calls

**Methods:**
- `searchTeachers()` - Search teachers with filters
- `getTeacherById()` - Get single teacher details

**Example Usage:**
```dart
final service = TeacherSearchService(authenticatedApi);

// Search by city
final result = await service.searchTeachers(cityArea: 'Karachi');

// Search with multiple filters
final result = await service.searchTeachers(
  cityArea: 'Karachi',
  board: 'cambridge',
  subject: 'Math',
  mode: 'online',
  page: 1,
  limit: 10,
);

// Access results
List<UserModel> teachers = result['teachers'];
int total = result['total'];
```

### 2. ✅ Updated `lib/screens/dashboard/tutor_list_screen.dart`

**Changes:**
- Removed dummy data
- Integrated with TeacherSearchService
- Added loading state (CircularProgressIndicator)
- Added error state (with retry button)
- Added empty state (when no results)
- Real-time search via API
- Displays teacher data from backend

---

## How It Works

### Student Search Flow:

```
1. Student opens app
   ↓
2. Student taps on search field in home tab
   ↓
3. TutorListScreen opens
   ↓
4. Shows "Ready to Search" prompt (no API call yet)
   ↓
5. Student enters city area (e.g., "Karachi")
   ↓
6. Student presses search button or Enter
   ↓
7. TutorListScreen calls API:
   GET /api/teacher/search?cityArea=Karachi
   ↓
8. Backend returns list of teachers
   ↓
9. App displays teachers in list
   ↓
10. Student taps on teacher card
    ↓
11. App shows teacher profile screen
```

**Note:** Search only executes when user explicitly searches, not on screen open.

### Search States:

**Initial State (No search yet):**
```
┌─────────────────────────┐
│                         │
│    🔍                   │
│  Search for Teachers    │
│                         │
│  Enter a city or area   │
│  name to find teachers  │
│                         │
└─────────────────────────┘
```

**Loading State:**
```
┌─────────────────────────┐
│                         │
│    ⏳ Loading...        │
│  Searching for          │
│  teachers...            │
│                         │
└─────────────────────────┘
```

**Results State:**
```
┌─────────────────────────┐
│  📍 4 Teachers Found    │
├─────────────────────────┤
│  👨‍🏫 Ahsan Ahmed        │
│  BS Computer Science    │
│  Math, Chemistry        │
│  📍 Johar Town, Lahore  │
│  💰 Rs. 1500/hr         │
├─────────────────────────┤
│  👨‍🏫 farha example      │
│  ...                    │
└─────────────────────────┘
```

**Error State:**
```
┌─────────────────────────┐
│                         │
│    ❌ Error             │
│  Failed to load         │
│  teachers               │
│                         │
│    [Retry Button]       │
│                         │
└─────────────────────────┘
```

**Empty State:**
```
┌─────────────────────────┐
│                         │
│    🔍                   │
│  No teachers found      │
│                         │
│  Try searching with     │
│  different city area    │
│                         │
└─────────────────────────┘
```

---

## Teacher Card Display

Each teacher card shows:
- ✅ **Profile Picture** (or initials if no image)
- ✅ **Full Name**
- ✅ **Qualification**
- ✅ **Subjects** (up to 3 shown)
- ✅ **Location/Address**
- ✅ **Hourly Fee**
- ✅ **Tap to view full profile**

---

## Search Features

### Current Features:
- ✅ Search by city area
- ✅ Real-time API integration
- ✅ Loading indicator
- ✅ Error handling with retry
- ✅ Empty state message
- ✅ Teacher count display
- ✅ Tap teacher to view profile

### Future Features (TODO):
- 🔄 Advanced filters (board, subject, mode, class)
- 🔄 Sort by (rating, price, experience)
- 🔄 Pagination (load more)
- 🔄 Search history
- 🔄 Favorite teachers
- 🔄 Rating display

---

## Data Mapping

Backend field → App display:

| Backend Field | UserModel Field | Display |
|--------------|-----------------|---------|
| `_id` | `id` | Hidden |
| `fullName` | `name` | Teacher Name |
| `category` | `role` | Hidden (always teacher) |
| `board` | Custom | Profile detail |
| `classes` | Custom | Profile detail |
| `subjects` | `subjects` | Subject chips |
| `mode` | Custom | Profile detail |
| `address` | `address` | Location text |
| `cityArea` | Custom | Location text |
| `qualification` | `qualification` | Below name |
| `hourlyFee` | `hourlyRate` | "Rs. 1500/hr" |
| `avgRating` | Custom | ⭐ (future) |
| `totalRatings` | Custom | (future) |

---

## Console Logs

When searching, you'll see:

```
🔍 Searching teachers: api/teacher/search?cityArea=Karachi&page=1&limit=10
📥 Search Response: [success, message, data]
✅ Found 4 teachers
✅ Loaded 4 teachers
```

If error occurs:
```
❌ Search error: HttpException: Cannot connect to server
```

---

## Testing Steps

### 1. **Test Search from Home Tab:**
```
1. Login as student
2. Go to Home tab
3. Tap search bar
4. Enter "Karachi"
5. Press search or tap search icon
6. Should navigate to teacher list
7. Should show loading
8. Should show teachers from Karachi
```

### 2. **Test Empty Search:**
```
1. Go to teacher list screen
2. Enter "NonExistentCity"
3. Press search
4. Should show "No teachers found"
```

### 3. **Test Error Handling:**
```
1. Stop backend server
2. Try to search
3. Should show error state
4. Tap "Retry" button
5. Should try again
```

### 4. **Test Teacher Profile:**
```
1. Search for teachers
2. Tap on any teacher card
3. Should navigate to teacher profile
4. Should show all teacher details
```

---

## API Service Architecture

```
HomeTab
  ↓ (tap search)
TutorListScreen
  ↓ (needs teachers)
TeacherSearchService
  ↓ (makes API call)
AuthenticatedApiService
  ↓ (adds token)
ApiService
  ↓ (HTTP request)
Backend API
  ↓ (response)
TeacherSearchService
  ↓ (parse response)
TutorListScreen
  ↓ (display)
UI (Teacher Cards)
```

---

## Authentication

The search API requires authentication:
- ✅ Token automatically included via `AuthenticatedApiService`
- ✅ Token from login/registration saved in SharedPreferences
- ✅ Token sent in header: `Authorization: Bearer <token>`

---

## Error Messages

### Common Errors:

**Cannot connect to server:**
```
❌ Cannot connect to server at http://192.168.1.10:8080
Error: Connection refused
```
**Solution:** Check backend is running

**Unauthorized (401):**
```
❌ Server error (401): Unauthorized
```
**Solution:** Re-login to refresh token

**No results:**
```
No teachers found
Try searching with different city area
```
**Solution:** Try different search terms

---

## Quick Reference

### Search by City:
```dart
final result = await teacherSearchService.searchTeachers(
  cityArea: 'Karachi',
);
```

### Search with Multiple Filters:
```dart
final result = await teacherSearchService.searchTeachers(
  cityArea: 'Karachi',
  board: 'cambridge',
  subject: 'Math',
  mode: 'online',
  className: '10',
  page: 1,
  limit: 20,
);
```

### Access Results:
```dart
List<UserModel> teachers = result['teachers'];
int total = result['total'];
int page = result['page'];
int limit = result['limit'];
```

---

## Status: ✅ READY TO TEST!

**Teacher search API is fully integrated and ready for testing!**

Try searching for teachers from the student dashboard now! 🚀

---

**Last Updated:** November 15, 2025

