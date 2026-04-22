# Course Registration Feature Documentation

## Overview
This feature allows teachers to add, view, and manage courses they offer to students. The feature includes a complete course management system with a user-friendly interface.

## Feature Components

### 1. Course Model (`lib/models/course_model.dart`)
Defines the data structure for a course with the following fields:
- **id**: Unique course identifier (auto-generated)
- **courseName**: Name of the course (e.g., "Advanced Mathematics")
- **classDays**: Days when the class is held (e.g., "Monday, Wednesday, Friday")
- **startTime**: Class start time in HH:mm format (24-hour)
- **endTime**: Class end time in HH:mm format (24-hour)
- **teacherId**: ID of the teacher offering the course
- **createdAt**: Timestamp of course creation
- **updatedAt**: Timestamp of last update

### 2. Course Service (`lib/services/course_service.dart`)
Handles all API communications for course management:

#### API Endpoints Used:
- `POST /courses` - Add a new course
- `GET /courses/teacher` - Get all courses for the authenticated teacher
- `PUT /courses/:id` - Update an existing course
- `DELETE /courses/:id` - Delete a course
- `GET /courses` - Get all available courses (for students)

#### Methods:
- `addCourse(token, course)` - Creates a new course
- `getTeacherCourses(token)` - Fetches all courses for the teacher
- `updateCourse(token, courseId, course)` - Updates course details
- `deleteCourse(token, courseId)` - Removes a course
- `getAllCourses(token)` - Retrieves all courses (for students)

### 3. Add Course Screen (`lib/screens/course/add_course_screen.dart`)
A form screen for teachers to add new courses with:

#### Form Fields:
1. **Course Name**
   - Text input field
   - Required, minimum 3 characters
   - Example: "Advanced Mathematics"

2. **Class Days**
   - Multi-select chip buttons for days of the week
   - Days: Monday, Tuesday, Wednesday, Thursday, Friday, Saturday, Sunday
   - At least one day must be selected
   - Selected days are stored as comma-separated string

3. **Start Time**
   - Time picker for selecting class start time
   - 12-hour format display (e.g., "9:00 AM")
   - Stored in 24-hour format (e.g., "09:00")

4. **End Time**
   - Time picker for selecting class end time
   - 12-hour format display (e.g., "11:00 AM")
   - Stored in 24-hour format (e.g., "11:00")
   - Validation: Must be after start time

#### Features:
- Real-time form validation
- Loading state during API calls
- Success/error feedback via SnackBars
- Returns to previous screen on success
- Clean, modern UI with Material Design

### 4. My Courses Screen (`lib/screens/course/my_courses_screen.dart`)
Displays all courses created by the teacher with management options:

#### Features:
- **List View**: Shows all courses created by the teacher
- **Course Cards**: Each card displays:
  - Course name (title)
  - Class days with calendar icon
  - Time range with clock icon (formatted in 12-hour format)
  - Delete button
  
- **Empty State**: When no courses exist, shows:
  - Friendly message
  - Direct "Add Course" button
  
- **Actions**:
  - Pull-to-refresh
  - Delete course (with confirmation dialog)
  - Add new course (floating action button)
  
- **Error Handling**:
  - Displays error messages
  - Retry button on errors
  - Loading indicators

### 5. Teacher Dashboard Integration (`lib/screens/dashboard/tabs/home_tab.dart`)
Updated teacher dashboard with quick action cards:

#### Quick Actions Added:
1. **Add New Course**
   - Icon: Add circle icon
   - Color: Primary color
   - Action: Opens Add Course screen
   - Shows success message on course addition

2. **My Courses**
   - Icon: School icon
   - Color: Secondary color
   - Action: Opens My Courses list screen
   - Allows viewing and managing all courses

## User Flow

### For Teachers:

1. **Adding a Course**:
   ```
   Dashboard → "Add New Course" → Fill form → Submit → Success message → Return to dashboard
   ```
   
2. **Viewing Courses**:
   ```
   Dashboard → "My Courses" → View course list → (Optional) Delete course
   ```

3. **Managing Courses**:
   ```
   My Courses Screen → Tap delete icon → Confirm deletion → Course removed
   ```

## API Request/Response Examples

### Add Course Request:
```json
POST /courses
Headers: {
  "Authorization": "Bearer <token>",
  "Content-Type": "application/json"
}
Body: {
  "course_name": "Advanced Mathematics",
  "class_days": "Monday, Wednesday, Friday",
  "start_time": "09:00",
  "end_time": "11:00"
}
```

### Add Course Response:
```json
{
  "course": {
    "id": 1,
    "course_name": "Advanced Mathematics",
    "class_days": "Monday, Wednesday, Friday",
    "start_time": "09:00",
    "end_time": "11:00",
    "teacher_id": 5,
    "created_at": "2025-12-07T10:30:00Z",
    "updated_at": "2025-12-07T10:30:00Z"
  }
}
```

### Get Teacher Courses Response:
```json
{
  "courses": [
    {
      "id": 1,
      "course_name": "Advanced Mathematics",
      "class_days": "Monday, Wednesday, Friday",
      "start_time": "09:00",
      "end_time": "11:00",
      "teacher_id": 5,
      "created_at": "2025-12-07T10:30:00Z",
      "updated_at": "2025-12-07T10:30:00Z"
    }
  ]
}
```

## UI/UX Features

### Design Patterns:
- **Consistent Color Scheme**: Uses app's primary and secondary colors
- **Material Design**: Follows Material Design 3 guidelines
- **Responsive Layout**: Adapts to different screen sizes
- **Loading States**: Shows progress indicators during API calls
- **Error States**: Clear error messages with retry options
- **Empty States**: Friendly messages with call-to-action buttons

### User Feedback:
- Success SnackBars (green) for successful operations
- Error SnackBars (red) for failures
- Confirmation dialogs for destructive actions (delete)
- Loading indicators during async operations

### Accessibility:
- Clear labels and hints
- Proper icon usage
- Sufficient touch target sizes
- Color contrast compliance

## File Structure
```
lib/
├── models/
│   └── course_model.dart          # Course data model
├── services/
│   └── course_service.dart        # Course API service
├── screens/
│   ├── course/
│   │   ├── add_course_screen.dart # Add new course form
│   │   └── my_courses_screen.dart # View/manage courses
│   └── dashboard/
│       └── tabs/
│           └── home_tab.dart      # Updated with course actions
└── main.dart                      # Updated with course routes
```

## Routes Registered
- `/add-course` - Add Course Screen
- `/my-courses` - My Courses List Screen

## Dependencies Used
- `provider` - State management
- `http` - API communication
- `flutter/material` - UI components

## Validation Rules

### Course Name:
- Required field
- Minimum 3 characters
- Maximum: No limit (database dependent)

### Class Days:
- At least one day must be selected
- Multiple days allowed
- Stored as comma-separated string

### Time:
- Both start and end times required
- End time must be after start time
- Stored in 24-hour format (HH:mm)
- Displayed in 12-hour format with AM/PM

## Error Handling

The feature handles various error scenarios:
1. **Network Errors**: "No internet connection" message
2. **Authentication Errors**: Token validation
3. **Validation Errors**: Form field validation
4. **API Errors**: Server error messages displayed
5. **Parsing Errors**: Graceful fallbacks

## Testing Checklist

- [ ] Add course with valid data
- [ ] Add course with invalid data (validation)
- [ ] View empty course list
- [ ] View populated course list
- [ ] Delete course
- [ ] Cancel course deletion
- [ ] Handle network errors
- [ ] Handle API errors
- [ ] Time validation (end time after start time)
- [ ] Day selection (minimum one day)
- [ ] Navigation from dashboard
- [ ] Loading states display correctly
- [ ] Error states display correctly
- [ ] Success messages display correctly

## Future Enhancements

Potential improvements for future versions:
1. **Edit Course**: Allow teachers to edit existing courses
2. **Course Details**: More fields (description, price, capacity)
3. **Student Enrollment**: Track which students enrolled
4. **Schedule Conflict Detection**: Warn about overlapping courses
5. **Recurring Patterns**: More complex scheduling options
6. **Course Materials**: Attach files/resources to courses
7. **Course Analytics**: View enrollment statistics
8. **Search/Filter**: Search and filter courses in list
9. **Sorting**: Sort courses by name, date, etc.
10. **Bulk Operations**: Delete or modify multiple courses

## Notes for Backend Development

The backend should implement the following endpoints:

1. **POST /courses**
   - Create new course
   - Requires authentication (teacher role)
   - Returns created course with ID

2. **GET /courses/teacher**
   - Get all courses for authenticated teacher
   - Requires authentication
   - Returns array of courses

3. **PUT /courses/:id**
   - Update course details
   - Requires authentication (teacher must own course)
   - Returns updated course

4. **DELETE /courses/:id**
   - Delete course
   - Requires authentication (teacher must own course)
   - Returns success status

5. **GET /courses**
   - Get all available courses (for students)
   - May require authentication
   - Returns array of all courses

## Security Considerations

- All API calls require authentication token
- Teachers can only manage their own courses
- Input validation on both client and server
- Secure token storage using shared_preferences
- HTTPS for all API communications

## Conclusion

The course registration feature provides a complete solution for teachers to manage their course offerings. The implementation follows Flutter best practices, includes proper error handling, and provides a smooth user experience with clear feedback at every step.

