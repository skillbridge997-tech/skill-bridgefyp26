import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:student_tutor_app/models/course_model.dart';
import 'package:student_tutor_app/providers/auth_provider.dart';
import 'package:student_tutor_app/screens/course/course_detail_screen.dart';
import 'package:student_tutor_app/services/student_course_service.dart';
import 'package:student_tutor_app/utils/constants.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class CoursesTab extends StatefulWidget {
  final String teacherId;

  const CoursesTab({
    super.key,
    required this.teacherId,
  });

  @override
  State<CoursesTab> createState() => _CoursesTabState();
}

class _CoursesTabState extends State<CoursesTab> {
  final StudentCourseService _courseService = StudentCourseService();
  List<CourseModel> _courses = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadTeacherCourses();
  }

  Future<void> _loadTeacherCourses() async {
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

      // Get all courses and filter by teacher ID
      final allCourses = await _courseService.getAllCourses(token);

      // Debug: Print all courses and teacher IDs
      if (kDebugMode) {
        print('🔍 Total courses fetched: ${allCourses.length}');
        print('🔍 Looking for teacher ID: ${widget.teacherId}');
        for (var course in allCourses) {
          print('🔍 Course: ${course.title}');
          print('🔍   - Course teacher ID: ${course.teacherId}');
          print('🔍   - Profile teacher ID: ${widget.teacherId}');
          print('🔍   - Match: ${course.teacherId == widget.teacherId}');
        }
      }

      // Filter courses by teacher ID
      final teacherCourses = allCourses.where((course) {
        return course.teacherId == widget.teacherId;
      }).toList();

      if (kDebugMode) {
        print('🔍 Filtered courses for this teacher: ${teacherCourses.length}');
        if (teacherCourses.isEmpty && allCourses.isNotEmpty) {
          print('⚠️ WARNING: No courses matched teacher ID ${widget.teacherId}');
          print('⚠️ This teacher has no courses, or teacher ID mismatch');
        }
      }

      if (mounted) {
        setState(() {
          _courses = teacherCourses;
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

  String _formatDate(String date) {
    try {
      if (date.isEmpty) return 'N/A';

      DateTime? dateTime;

      if (date.contains('-')) {
        final parts = date.split('-');
        if (parts.length == 3) {
          final year = int.tryParse(parts[0]);
          final month = int.tryParse(parts[1]);
          final day = int.tryParse(parts[2]);

          if (year != null &&
              month != null &&
              day != null &&
              month >= 1 &&
              month <= 12 &&
              day >= 1 &&
              day <= 31) {
            dateTime = DateTime(year, month, day);
          }
        }
      }

      dateTime ??= DateTime.tryParse(date);

      if (dateTime != null) {
        const months = [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec'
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
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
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
                onPressed: _loadTeacherCourses,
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

    if (_courses.isEmpty) {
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
                'No Courses Available',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'This teacher has not added any courses yet',
                textAlign: TextAlign.center,
                style: TextStyle(color: kTextLightColor),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(kDefaultPadding),
      itemCount: _courses.length,
      itemBuilder: (context, index) {
        final course = _courses[index];
        return _buildCourseCard(course);
      },
    );
  }

  Widget _buildCourseCard(CourseModel course) {
    String? thumbnailUrl;
    if (course.demoVideoUrl != null && course.demoVideoUrl!.isNotEmpty) {
      final videoId = YoutubePlayer.convertUrlToId(course.demoVideoUrl!);
      if (videoId != null) {
        thumbnailUrl = 'https://img.youtube.com/vi/$videoId/hqdefault.jpg';
      }
    }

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
        child: Column(
          children: [
            if (thumbnailUrl != null)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(kDefaultBorderRadius)),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.network(
                      thumbnailUrl,
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, _, __) => Container(
                        height: 150,
                        color: Colors.grey.shade200,
                        child: const Center(child: Icon(Icons.video_library_outlined, size: 50, color: Colors.grey)),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.play_arrow, color: Colors.white, size: 30),
                    ),
                  ],
                ),
              ),

            Padding(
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

                  // Schedule
                  Row(
                    children: [
                      const Icon(Icons.calendar_today,
                          size: 14, color: kTextLightColor),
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
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.access_time,
                          size: 14, color: kTextLightColor),
                      const SizedBox(width: 4),
                      Text(
                        '${_formatTime(course.startTime)} - ${_formatTime(course.endTime)}',
                        style: const TextStyle(
                          color: kTextLightColor,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.event_note,
                          size: 14, color: kTextLightColor),
                      const SizedBox(width: 4),
                      Text(
                        '${_formatDate(course.startDate)} - ${_formatDate(course.endDate)}',
                        style: const TextStyle(
                          color: kTextLightColor,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Footer: Fee and Students
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: kSecondaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Fee
                        Row(
                          children: [
                            const Icon(Icons.payments,
                                size: 18, color: kSecondaryColor),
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

                        // Total hours
                        Row(
                          children: [
                            const Icon(Icons.timer, size: 18, color: kPrimaryColor),
                            const SizedBox(width: 4),
                            Text(
                              '${course.totalCreditHours} hrs',
                              style: const TextStyle(
                                color: kPrimaryColor,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        // Students enrolled
                        if (course.studentCount != null)
                          Row(
                            children: [
                              const Icon(Icons.people,
                                  size: 18, color: kTextLightColor),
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
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
