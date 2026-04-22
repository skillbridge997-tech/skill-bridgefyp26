import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:student_tutor_app/models/course_model.dart';
import 'package:student_tutor_app/providers/auth_provider.dart';
import 'package:student_tutor_app/services/student_course_service.dart';
import 'package:student_tutor_app/utils/constants.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class CourseDetailScreen extends StatefulWidget {
  final CourseModel course;

  const CourseDetailScreen({
    super.key,
    required this.course,
  });

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  final StudentCourseService _courseService = StudentCourseService();
  bool _isEnrolling = false;
  YoutubePlayerController? _videoController;

  @override
  void initState() {
    super.initState();
    if (widget.course.demoVideoUrl != null && widget.course.demoVideoUrl!.isNotEmpty) {
      final videoId = YoutubePlayer.convertUrlToId(widget.course.demoVideoUrl!);
      if (videoId != null) {
        _videoController = YoutubePlayerController(
          initialVideoId: videoId,
          flags: const YoutubePlayerFlags(
            autoPlay: false,
            mute: false,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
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

  Future<void> _enrollInCourse() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Enroll in Course'),
        content: Text(
          'Are you sure you want to enroll in "${widget.course.title}"?\n\n'
          'Fee: Rs. ${widget.course.hourlyFee.toStringAsFixed(0)}/hr\n'
          'Total Hours: ${widget.course.totalCreditHours}',
        ),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Enroll'),
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _isEnrolling = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final token = authProvider.token;

      if (token == null) {
        throw Exception('Authentication token not found');
      }

      if (widget.course.id == null) {
        throw Exception('Course ID not found');
      }

      await _courseService.enrollInCourse(token, widget.course.id!);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Successfully enrolled in course!'),
            backgroundColor: kSecondaryColor,
          ),
        );
        Navigator.pop(context, true); // Return true to indicate enrollment success
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: kErrorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isEnrolling = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: const Text('Course Details'),
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Section
            Container(
              color: kPrimaryColor,
              padding: const EdgeInsets.all(kDefaultPadding * 1.5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    widget.course.title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Subject and Level
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          widget.course.subject,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          widget.course.classLevel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Content Section
            Padding(
              padding: const EdgeInsets.all(kDefaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Demo Video Section
                  if (_videoController != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
                        child: YoutubePlayer(
                          controller: _videoController!,
                          showVideoProgressIndicator: true,
                          progressIndicatorColor: kPrimaryColor,
                          progressColors: const ProgressBarColors(
                            playedColor: kPrimaryColor,
                            handleColor: kPrimaryColor,
                          ),
                        ),
                      ),
                    ),

                  // Teacher Card
                  if (widget.course.teacherName != null)
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: kAccentColor.withValues(alpha: 0.2),
                              child: const Icon(
                                Icons.person,
                                size: 30,
                                color: kAccentColor,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Instructor',
                                    style: TextStyle(
                                      color: kTextLightColor,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    widget.course.teacherName!,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: kTextColor,
                                    ),
                                  ),
                                  if (widget.course.teacherRating != null)
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.star,
                                          size: 16,
                                          color: kRatingColor,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          widget.course.teacherRating!
                                              .toStringAsFixed(1),
                                          style: const TextStyle(
                                            color: kTextColor,
                                            fontWeight: FontWeight.w600,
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
                    ),
                  const SizedBox(height: 16),

                  // Description
                  _buildSectionTitle('About this Course'),
                  const SizedBox(height: 8),
                  Text(
                    widget.course.description,
                    style: const TextStyle(
                      color: kTextColor,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Schedule Details
                  _buildSectionTitle('Schedule'),
                  const SizedBox(height: 12),
                  _buildInfoRow(
                    Icons.calendar_today,
                    'Class Days',
                    widget.course.classDays,
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    Icons.access_time,
                    'Time',
                    '${_formatTime(widget.course.startTime)} - ${_formatTime(widget.course.endTime)}',
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    Icons.event_note,
                    'Duration',
                    '${_formatDate(widget.course.startDate)} - ${_formatDate(widget.course.endDate)}',
                  ),
                  const SizedBox(height: 24),

                  // Course Details
                  _buildSectionTitle('Course Details'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDetailCard(
                          Icons.timer,
                          'Total Hours',
                          '${widget.course.totalCreditHours}',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildDetailCard(
                          Icons.payments,
                          'Hourly Fee',
                          'Rs. ${widget.course.hourlyFee.toStringAsFixed(0)}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (widget.course.studentCount != null)
                    _buildDetailCard(
                      Icons.people,
                      'Students Enrolled',
                      '${widget.course.studentCount}',
                    ),
                  const SizedBox(height: 24),

                  // Enrolled students list (visible to teacher/owner)
                  Builder(
                    builder: (context) {
                      final authProvider = Provider.of<AuthProvider>(context);
                      final isTeacher = authProvider.user?.role == 'tutor' ||
                          authProvider.user?.id == widget.course.teacherId;
                      if (!isTeacher) return const SizedBox.shrink();
                      if (widget.course.students == null || widget.course.students!.isEmpty) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionTitle('Enrolled Students'),
                            const SizedBox(height: 8),
                            const Text('No students enrolled yet.'),
                            const SizedBox(height: 16),
                          ],
                        );
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('Enrolled Students'),
                          const SizedBox(height: 8),
                          Card(
                            elevation: 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(kDefaultBorderRadius),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                children: widget.course.students!.map((s) {
                                  return ListTile(
                                    leading: CircleAvatar(
                                      radius: 22,
                                      backgroundColor: kAccentColor.withValues(alpha: 0.1),
                                      backgroundImage: (s.profilePicUrl != null && s.profilePicUrl!.isNotEmpty)
                                          ? NetworkImage(s.profilePicUrl!) as ImageProvider
                                          : null,
                                      child: (s.profilePicUrl == null || s.profilePicUrl!.isEmpty)
                                          ? Text(
                                              (s.fullName != null && s.fullName!.isNotEmpty)
                                                  ? s.fullName!.split(' ').map((p) => p.isNotEmpty ? p[0] : '').take(2).join().toUpperCase()
                                                  : 'S',
                                              style: const TextStyle(color: kAccentColor, fontWeight: FontWeight.bold),
                                            )
                                          : null,
                                    ),
                                    title: Text(
                                      s.fullName ?? 'Student',
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                    subtitle: Text(s.email ?? 'No email'),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.email_outlined, color: kPrimaryColor),
                                      onPressed: () {
                                        // Optionally implement contact action
                                      },
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      );
                    },
                  ),

                  // Total Cost
                  Card(
                    color: kPrimaryColor.withValues(alpha: 0.1),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(kDefaultBorderRadius),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Estimated Total Cost',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: kTextColor,
                            ),
                          ),
                          Text(
                            'Rs. ${(widget.course.hourlyFee * widget.course.totalCreditHours).toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: kPrimaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 80), // Space for button
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Builder(
        builder: (context) {
          final authProvider = Provider.of<AuthProvider>(context, listen: false);
          final isTeacher = authProvider.user?.role == 'tutor' ||
              authProvider.user?.role == 'teacher';

          // Hide enroll button for teachers - only students can enroll
          if (isTeacher) {
            return const SizedBox.shrink();
          }

          return Container(
            padding: const EdgeInsets.all(kDefaultPadding),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: ElevatedButton(
                onPressed: _isEnrolling ? null : _enrollInCourse,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(kDefaultBorderRadius),
                  ),
                  elevation: 2,
                ),
                child: _isEnrolling
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Enroll Now',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: kTextColor,
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: kPrimaryColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: kTextLightColor,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  color: kTextColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailCard(IconData icon, String label, String value) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 28, color: kPrimaryColor),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: kTextLightColor,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: kTextColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
