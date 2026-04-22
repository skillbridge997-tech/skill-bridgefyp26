import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:student_tutor_app/models/course_model.dart';
import 'package:student_tutor_app/models/enrollment_model.dart';
import 'package:student_tutor_app/providers/auth_provider.dart';
import 'package:student_tutor_app/services/student_course_service.dart';
import 'package:student_tutor_app/utils/constants.dart';

class MyEnrollmentsScreen extends StatefulWidget {
  static const routeName = '/my-enrollments';

  const MyEnrollmentsScreen({super.key});

  @override
  State<MyEnrollmentsScreen> createState() => _MyEnrollmentsScreenState();
}

class _MyEnrollmentsScreenState extends State<MyEnrollmentsScreen> {
  final StudentCourseService _courseService = StudentCourseService();
  List<EnrollmentModel> _enrollments = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadEnrollments();
  }

  Future<void> _loadEnrollments() async {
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

      final enrollments = await _courseService.getMyEnrollments(token);

      if (mounted) {
        setState(() {
          _enrollments = enrollments;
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

  String _formatDate(String date) {
    try {
      if (date.isEmpty) return 'N/A';

      DateTime? dateTime = DateTime.tryParse(date);

      if (dateTime != null) {
        const months = [
          'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
        ];
        return '${months[dateTime.month - 1]} ${dateTime.day}, ${dateTime.year}';
      }
    } catch (e) {
      print('Error parsing date: $date - $e');
    }
    return date;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: const Text('My Enrolled Courses'),
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadEnrollments,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _buildErrorState()
              : _enrollments.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.all(kDefaultPadding),
                      itemCount: _enrollments.length,
                      itemBuilder: (context, index) {
                        final enrollment = _enrollments[index];
                        return _buildEnrollmentCard(enrollment);
                      },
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
              'Error loading enrollments',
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
              onPressed: _loadEnrollments,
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
              'No Enrollments Yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Browse courses and enroll to start learning!',
              textAlign: TextAlign.center,
              style: TextStyle(color: kTextLightColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnrollmentCard(EnrollmentModel enrollment) {
    // Extract course info from enrollment
    CourseModel? course;
    String title = 'Unknown Course';
    String description = '';

    if (enrollment.course is Map) {
      final courseMap = enrollment.course as Map;
      title = courseMap['title'] as String? ?? 'Unknown Course';
      description = courseMap['description'] as String? ?? '';

      // Create CourseModel from map if available
      try {
        course = CourseModel.fromJson(Map<String, dynamic>.from(courseMap));
      } catch (e) {
        print('Error parsing course: $e');
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Enrolled Badge and Date
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: kSecondaryColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'ENROLLED',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  'Enrolled on ${_formatDate(enrollment.createdAt ?? '')}',
                  style: const TextStyle(
                    color: kTextLightColor,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Course Title
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: kTextColor,
                  ),
            ),
            if (description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: kTextLightColor,
                  fontSize: 14,
                ),
              ),
            ],

            // Additional course details if available
            if (course != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (course.subject.isNotEmpty) ...[
                    const Icon(Icons.book, size: 16, color: kPrimaryColor),
                    const SizedBox(width: 4),
                    Text(
                      course.subject,
                      style: const TextStyle(
                        color: kPrimaryColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                  if (course.classLevel.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: kPrimaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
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
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: kPrimaryColor.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    if (course.totalCreditHours > 0)
                      _buildInfoItem(
                        Icons.timer,
                        '${course.totalCreditHours} hrs',
                      ),
                    if (course.hourlyFee > 0)
                      _buildInfoItem(
                        Icons.payments,
                        'Rs. ${course.hourlyFee.toStringAsFixed(0)}/hr',
                      ),
                    if (course.classDays.isNotEmpty)
                      _buildInfoItem(
                        Icons.calendar_today,
                        course.classDays.split(',').length.toString() + ' days',
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: kPrimaryColor),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            color: kTextColor,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

