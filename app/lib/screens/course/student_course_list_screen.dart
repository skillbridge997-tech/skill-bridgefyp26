import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:student_tutor_app/models/course_model.dart';
import 'package:student_tutor_app/providers/auth_provider.dart';
import 'package:student_tutor_app/screens/course/course_detail_screen.dart';
import 'package:student_tutor_app/services/student_course_service.dart';
import 'package:student_tutor_app/utils/constants.dart';

class StudentCourseListScreen extends StatefulWidget {
  static const routeName = '/student-courses';

  const StudentCourseListScreen({super.key});

  @override
  State<StudentCourseListScreen> createState() => _StudentCourseListScreenState();
}

class _StudentCourseListScreenState extends State<StudentCourseListScreen> {
  final StudentCourseService _courseService = StudentCourseService();
  List<CourseModel> _courses = [];
  List<CourseModel> _filteredCourses = [];
  bool _isLoading = true;
  String? _errorMessage;
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCourses() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final token = authProvider.token;

      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final courses = await _courseService.getAllCourses(token);

      if (mounted) {
        setState(() {
          _courses = courses;
          _filteredCourses = courses;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  void _filterCourses(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredCourses = _courses;
      } else {
        _filteredCourses = _courses.where((course) {
          return course.title.toLowerCase().contains(query.toLowerCase()) ||
              course.subject.toLowerCase().contains(query.toLowerCase()) ||
              (course.teacherName?.toLowerCase().contains(query.toLowerCase()) ?? false);
        }).toList();
      }
    });
  }

  void _filterByLevel(String level) {
    setState(() {
      _selectedFilter = level;
      if (level == 'All') {
        _filteredCourses = _courses;
      } else {
        _filteredCourses = _courses.where((course) {
          return course.classLevel == level;
        }).toList();
      }
    });
  }

  String _formatTime(String time) {
    try {
      final parts = time.split(':');
      if (parts.length >= 2) {
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);
        final period = hour >= 12 ? 'PM' : 'AM';
        final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
        return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
      }
    } catch (e) {
      // If parsing fails, return original time
    }
    return time;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: const Text('Browse Courses'),
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadCourses,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            color: kPrimaryColor,
            padding: const EdgeInsets.fromLTRB(
              kDefaultPadding,
              0,
              kDefaultPadding,
              kDefaultPadding,
            ),
            child: TextField(
              controller: _searchController,
              onChanged: _filterCourses,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search courses, subjects, teachers...',
                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
                prefixIcon: const Icon(Icons.search, color: Colors.white),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.white),
                        onPressed: () {
                          _searchController.clear();
                          _filterCourses('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.2),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(kDefaultBorderRadius),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Filter Chips
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: kDefaultPadding,
              vertical: 8,
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('All'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Beginner'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Intermediate'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Advanced'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Expert'),
                ],
              ),
            ),
          ),

          // Courses List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                    ? _buildErrorState()
                    : _filteredCourses.isEmpty
                        ? _buildEmptyState()
                        : ListView.builder(
                            padding: const EdgeInsets.all(kDefaultPadding),
                            itemCount: _filteredCourses.length,
                            itemBuilder: (context, index) {
                              final course = _filteredCourses[index];
                              return _buildCourseCard(course);
                            },
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => _filterByLevel(label),
      backgroundColor: Colors.white,
      selectedColor: kPrimaryColor,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : kTextColor,
        fontWeight: FontWeight.w500,
      ),
      checkmarkColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: kErrorColor,
              size: 60,
            ),
            const SizedBox(height: 16),
            Text(
              'Error loading courses',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: kTextLightColor),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadCourses,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryColor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.school_outlined,
              size: 80,
              color: kTextLightColor.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No Courses Found',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              _searchController.text.isNotEmpty
                  ? 'Try a different search term'
                  : 'No courses available at the moment',
              textAlign: TextAlign.center,
              style: const TextStyle(color: kTextLightColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCourseCard(CourseModel course) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CourseDetailScreen(course: course),
            ),
          );
        },
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title and Level
              Row(
                children: [
                  Expanded(
                    child: Text(
                      course.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: kTextColor,
                          ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: kPrimaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      course.classLevel,
                      style: const TextStyle(
                        color: kPrimaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Subject
              Row(
                children: [
                  const Icon(Icons.book, size: 16, color: kPrimaryColor),
                  const SizedBox(width: 4),
                  Text(
                    course.subject,
                    style: const TextStyle(
                      color: kSecondaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Teacher Info
              if (course.teacherName != null)
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: kAccentColor.withValues(alpha: 0.2),
                      child: const Icon(
                        Icons.person,
                        size: 16,
                        color: kAccentColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        course.teacherName!,
                        style: const TextStyle(
                          color: kTextColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (course.teacherRating != null)
                      Row(
                        children: [
                          const Icon(Icons.star, size: 16, color: kRatingColor),
                          const SizedBox(width: 4),
                          Text(
                            course.teacherRating!.toStringAsFixed(1),
                            style: const TextStyle(
                              color: kTextColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              const SizedBox(height: 12),

              // Description
              Text(
                course.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: kTextLightColor,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 12),

              // Time and Days
              Row(
                children: [
                  const Icon(Icons.access_time, size: 16, color: kTextLightColor),
                  const SizedBox(width: 4),
                  Text(
                    '${_formatTime(course.startTime)} - ${_formatTime(course.endTime)}',
                    style: const TextStyle(
                      color: kTextLightColor,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Icon(Icons.calendar_today, size: 16, color: kTextLightColor),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      course.classDays,
                      style: const TextStyle(
                        color: kTextLightColor,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Footer: Fee and Students
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Fee
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: kSecondaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.payments, size: 18, color: kSecondaryColor),
                        const SizedBox(width: 8),
                        Text(
                          'Rs. ${course.hourlyFee.toStringAsFixed(0)}/hr',
                          style: const TextStyle(
                            color: kSecondaryColor,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Students enrolled
                  if (course.studentCount != null)
                    Row(
                      children: [
                        const Icon(Icons.people, size: 18, color: kTextLightColor),
                        const SizedBox(width: 4),
                        Text(
                          '${course.studentCount} enrolled',
                          style: const TextStyle(
                            color: kTextLightColor,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

