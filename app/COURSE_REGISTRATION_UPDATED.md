# Course Registration Feature - Updated Documentation

## Overview
This feature allows teachers to add, view, and manage courses they offer to students. The implementation is fully integrated with the backend API at `/api/teacher/courses`.

## Backend Integration

### API Endpoint
- **Base Endpoint**: `/api/teacher/courses`
- **Authentication**: Bearer token required in headers

### Request Body Structure
```json
{
  "title": "String",
  "description": "String",
  "subject": "String",
  "classLevel": "String",
  "startDate": "Date (YYYY-MM-DD)",
  "endDate": "Date (YYYY-MM-DD)",
  "classDays": ["String"],
  "startTime": "String (HH:mm)",
  "endTime": "String (HH:mm)",
  "hourlyFee": "Number",
  "totalCreditHours": "Number"
}
```

### Example Request
```json
POST /api/teacher/courses
Headers: {
  "Authorization": "Bearer <token>",
  "Content-Type": "application/json"
}
Body: {
  "title": "Advanced Flutter Development",
  "description": "Learn advanced Flutter concepts including state management, animations, and performance optimization",
  "subject": "Mobile Development",
  "classLevel": "Intermediate",
  "startDate": "2025-01-15",
  "endDate": "2025-03-15",
  "classDays": ["Monday", "Wednesday", "Friday"],
  "startTime": "10:00",
  "endTime": "11:30",
  "hourlyFee": 50,
  "totalCreditHours": 30
}
```

## Feature Components

### 1. Course Model (`lib/models/course_model.dart`)

#### Fields:
- **id** (String?): MongoDB _id from backend
- **title** (String): Course title (e.g., "Advanced Flutter Development")
- **description** (String): Detailed course description
- **subject** (String): Subject category (e.g., "Mobile Development")
- **classLevel** (String): Difficulty level - "Beginner", "Intermediate", "Advanced", "Expert"
- **startDate** (String): Course start date in YYYY-MM-DD format
- **endDate** (String): Course end date in YYYY-MM-DD format
- **classDays** (String): Comma-separated days (stored as string internally, sent as array to API)
- **startTime** (String): Class start time in HH:mm format (24-hour)
- **endTime** (String): Class end time in HH:mm format (24-hour)
- **hourlyFee** (double): Fee per hour in currency
- **totalCreditHours** (int): Total hours for the course
- **teacher** (String?): Teacher ID reference
- **createdAt** (String?): Timestamp
- **updatedAt** (String?): Timestamp

#### Key Methods:
- `fromJson()`: Converts API response to CourseModel
  - Handles `classDays` as both array and string
  - Converts array `["Monday", "Wednesday"]` to string `"Monday, Wednesday"`
  
- `toApiJson()`: Converts CourseModel to API request format
  - Converts comma-separated string to array
  - Excludes id and timestamps

### 2. Course Service (`lib/services/course_service.dart`)

#### Methods:

##### `addCourse(token, course)`
- **Endpoint**: `POST /api/teacher/courses`
- **Purpose**: Create a new course
- **Returns**: `Future<CourseModel>`
- **Error Handling**: Network errors, validation errors, server errors

##### `getTeacherCourses(token)`
- **Endpoint**: `GET /api/teacher/courses`
- **Purpose**: Fetch all courses for authenticated teacher
- **Returns**: `Future<List<CourseModel>>`

##### `updateCourse(token, courseId, course)`
- **Endpoint**: `PUT /api/teacher/courses/:id`
- **Purpose**: Update existing course
- **Returns**: `Future<CourseModel>`

##### `deleteCourse(token, courseId)`
- **Endpoint**: `DELETE /api/teacher/courses/:id`
- **Purpose**: Delete a course
- **Returns**: `Future<void>`

##### `getAllCourses(token)`
- **Endpoint**: `GET /api/teacher/courses/all`
- **Purpose**: Get all courses (for students to browse)
- **Returns**: `Future<List<CourseModel>>`

### 3. Add Course Screen (`lib/screens/course/add_course_screen.dart`)

#### Form Fields:

1. **Course Title**
   - Type: Text input
   - Validation: Required, minimum 3 characters
   - Example: "Advanced Flutter Development"

2. **Description**
   - Type: Multi-line text input (4 lines)
   - Validation: Required, minimum 10 characters
   - Example: "Learn advanced Flutter concepts..."

3. **Subject**
   - Type: Text input
   - Validation: Required
   - Example: "Mobile Development", "Mathematics", "Physics"

4. **Class Level**
   - Type: Dropdown
   - Options: Beginner, Intermediate, Advanced, Expert
   - Validation: Required (checked before submit)

5. **Start Date**
   - Type: Date picker
   - Range: Today to 1 year from today
   - Format: Displayed as "Jan 15, 2025", stored as "2025-01-15"
   - Validation: Required

6. **End Date**
   - Type: Date picker
   - Range: Start date to 2 years from today
   - Format: Displayed as "Mar 15, 2025", stored as "2025-03-15"
   - Validation: Required, must be after start date

7. **Class Days**
   - Type: Multi-select chips
   - Options: Mon, Tue, Wed, Thu, Fri, Sat, Sun
   - Validation: At least one day must be selected
   - Stored as: "Monday, Wednesday, Friday"
   - Sent to API as: ["Monday", "Wednesday", "Friday"]

8. **Start Time**
   - Type: Time picker
   - Format: Displayed as "10:00 AM", stored as "10:00"
   - Validation: Required

9. **End Time**
   - Type: Time picker
   - Format: Displayed as "11:30 AM", stored as "11:30"
   - Validation: Required, must be after start time

10. **Hourly Fee**
    - Type: Number input (decimal allowed)
    - Input restriction: Numbers and decimal point only
    - Validation: Required, must be valid number
    - Example: 50, 75.50

11. **Total Credit Hours**
    - Type: Integer input
    - Input restriction: Digits only
    - Validation: Required, must be valid integer
    - Example: 30, 40, 60

#### UI/UX Features:
- Clean, modern Material Design 3 interface
- Two-column layout for compact fields (Subject/Level, Dates, Times, Fee/Hours)
- Full-width layout for longer content (Title, Description)
- Visual feedback with colors:
  - Primary color for icons and focus
  - White background for input fields
  - Error color for validation messages
- Loading state during submission
- Success/Error feedback via SnackBars

### 4. My Courses Screen (`lib/screens/course/my_courses_screen.dart`)

#### Features:
- **Course List View**: Displays all teacher's courses
- **Rich Course Cards**: Each card shows:
  - Course title and subtitle (Subject • Level)
  - Description (2 lines max with ellipsis)
  - Calendar icon with class days
  - Clock icon with time range
  - Event icon with date range
  - Highlighted footer with:
    - Hourly fee (Rs. XX/hr)
    - Total credit hours (XX hours)
  - Delete button

- **Empty State**:
  - School icon
  - "No Courses Yet" message
  - "Add Course" call-to-action button

- **Loading State**: Circular progress indicator
- **Error State**: Error message with retry button
- **Pull-to-Refresh**: Manual refresh capability
- **Floating Action Button**: Quick access to add new course

#### Course Card Layout:
```
┌─────────────────────────────────────┐
│ Course Title              [Delete]  │
│ Subject • Level                     │
│                                     │
│ Description text here...            │
│                                     │
│ 📅 Monday, Wednesday, Friday        │
│ 🕐 10:00 AM - 11:30 AM             │
│ 📋 Jan 15, 2025 - Mar 15, 2025     │
│                                     │
│ ┌─────────────────────────────────┐│
│ │ 💰 Rs. 50/hr    ⏱️ 30 hours    ││
│ └─────────────────────────────────┘│
└─────────────────────────────────────┘
```

### 5. Teacher Dashboard Integration

#### Quick Actions:
1. **Add New Course**
   - Opens Add Course screen
   - Shows success message on return
   
2. **My Courses**
   - Opens course list screen
   - Manages all courses

## Validation Rules

### Form Validation:
1. **Title**: Required, min 3 characters
2. **Description**: Required, min 10 characters
3. **Subject**: Required
4. **Class Level**: Required (dropdown must be selected)
5. **Start Date**: Required, must be selected
6. **End Date**: Required, must be after start date
7. **Class Days**: At least one day must be selected
8. **Start Time**: Required
9. **End Time**: Required, must be after start time
10. **Hourly Fee**: Required, must be valid number
11. **Total Credit Hours**: Required, must be valid integer

### Data Format Validation:
- Dates: YYYY-MM-DD format
- Times: HH:mm format (24-hour)
- Fees: Decimal numbers (e.g., 50.00)
- Hours: Integer numbers
- Class Days: Array of day names

## Data Flow

### Adding a Course:
```
User fills form
    ↓
Validates all fields
    ↓
Creates CourseModel object
    ↓
Converts classDays to array
    ↓
POST /api/teacher/courses
    ↓
Receives created course with ID
    ↓
Shows success message
    ↓
Returns to previous screen
```

### Viewing Courses:
```
Screen loads
    ↓
Shows loading indicator
    ↓
GET /api/teacher/courses
    ↓
Parses response array
    ↓
Converts each to CourseModel
    ↓
Displays course cards
```

### Deleting a Course:
```
User taps delete button
    ↓
Shows confirmation dialog
    ↓
User confirms
    ↓
DELETE /api/teacher/courses/:id
    ↓
Success
    ↓
Refreshes course list
```

## Error Handling

### Network Errors:
- "No internet connection. Please check your network."
- Displays error state with retry button

### Validation Errors:
- Field-level validation with red error text
- SnackBar messages for complex validations

### API Errors:
- Displays server error message
- Fallback to generic error message

### Parsing Errors:
- Graceful handling of unexpected response formats
- Logs errors in debug mode

## Testing Checklist

### Add Course Form:
- [ ] All fields display correctly
- [ ] Title validation works (min 3 chars)
- [ ] Description validation works (min 10 chars)
- [ ] Subject field is required
- [ ] Class level dropdown works
- [ ] Date pickers open and select dates
- [ ] End date must be after start date
- [ ] Class days chips toggle correctly
- [ ] At least one day must be selected
- [ ] Time pickers work correctly
- [ ] End time must be after start time
- [ ] Hourly fee accepts decimal numbers
- [ ] Credit hours accepts only integers
- [ ] Submit button disabled while loading
- [ ] Success message shows after submission
- [ ] Returns to previous screen on success

### My Courses Screen:
- [ ] Shows loading state initially
- [ ] Displays all teacher's courses
- [ ] Course cards show all information
- [ ] Dates format correctly (Jan 15, 2025)
- [ ] Times format correctly (10:00 AM)
- [ ] Fees display correctly (Rs. 50/hr)
- [ ] Delete button shows confirmation dialog
- [ ] Delete removes course and refreshes list
- [ ] Empty state shows when no courses
- [ ] Floating action button navigates to add course
- [ ] Pull-to-refresh works
- [ ] Error state shows on API failure

### Dashboard Integration:
- [ ] "Add New Course" button visible for teachers
- [ ] "My Courses" button visible for teachers
- [ ] Navigation works correctly
- [ ] Success message shows after adding course

## File Structure
```
lib/
├── models/
│   └── course_model.dart           # Course data model with API conversion
├── services/
│   └── course_service.dart         # Course API service
├── screens/
│   ├── course/
│   │   ├── add_course_screen.dart  # Comprehensive course form
│   │   └── my_courses_screen.dart  # Course list and management
│   └── dashboard/
│       └── tabs/
│           └── home_tab.dart       # Updated with course actions
└── main.dart                        # Updated with course routes
```

## Routes
- `/add-course` → Add Course Screen
- `/my-courses` → My Courses List Screen

## Backend Requirements

### Database Schema (MongoDB):
```javascript
{
  teacher: ObjectId,              // Reference to User
  title: String,
  description: String,
  subject: String,
  classLevel: String,
  startDate: Date,
  endDate: Date,
  classDays: [String],
  startTime: String,
  endTime: String,
  hourlyFee: Number,
  totalCreditHours: Number,
  createdAt: Date,
  updatedAt: Date
}
```

### Required Endpoints:
1. `POST /api/teacher/courses` - Create course
2. `GET /api/teacher/my-courses` - Get teacher's courses
3. `PUT /api/teacher/courses/:id` - Update course
4. `DELETE /api/teacher/courses/:id` - Delete course
5. `GET /api/teacher/courses/all` - Get all courses (for students)

## Security Considerations
- All endpoints require authentication
- Teachers can only access/modify their own courses
- Input validation on both client and server
- Secure token storage
- HTTPS required for all API calls

## Future Enhancements
1. **Edit Course**: Allow editing existing courses
2. **Course Image**: Upload and display course images
3. **Course Categories**: More structured subject categorization
4. **Enrollment Management**: Track student enrollments
5. **Schedule Conflicts**: Detect overlapping courses
6. **Recurring Schedules**: More complex scheduling patterns
7. **Course Materials**: Attach documents, videos, etc.
8. **Reviews & Ratings**: Student feedback system
9. **Analytics**: Enrollment stats, revenue tracking
10. **Search & Filter**: Advanced course filtering
11. **Bulk Operations**: Import/export courses
12. **Templates**: Course templates for quick creation

## Known Limitations
- Course editing not yet implemented (delete and re-create for now)
- No image upload functionality
- No schedule conflict detection
- No enrollment tracking
- Class days are simple array (no complex recurring patterns)

## Dependencies
- `flutter/material.dart` - UI framework
- `flutter/services.dart` - Input formatters
- `provider` - State management
- `http` - API communication

## Conclusion
The course registration feature is fully functional and integrated with the backend API. Teachers can successfully create, view, and delete courses with all required fields. The UI is clean, modern, and user-friendly with comprehensive validation and error handling.

