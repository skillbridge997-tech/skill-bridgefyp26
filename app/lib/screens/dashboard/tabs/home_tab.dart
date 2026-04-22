import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:student_tutor_app/providers/auth_provider.dart';
import 'package:student_tutor_app/screens/course/add_course_screen.dart';
import 'package:student_tutor_app/screens/course/my_courses_screen.dart';
import 'package:student_tutor_app/screens/course/my_enrollments_screen.dart';
import 'package:student_tutor_app/screens/dashboard/tutor_list_screen.dart';
import 'package:student_tutor_app/screens/login/login_screen.dart';
import 'package:student_tutor_app/utils/constants.dart';
import 'package:student_tutor_app/services/course_service.dart';
import 'package:student_tutor_app/services/teacher_dashboard_service.dart';
import 'package:student_tutor_app/screens/tutor_profile/tutor_profile_screen.dart';
import 'package:student_tutor_app/models/user_model.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  // Raw courses response from backend (uses new API shape)
  List<dynamic> _coursesRaw = [];
  int? _selectedCourseIndex;
  String? _selectedCourseId; // kept for compatibility but selection driven by index
  // Each selected course will expose one or more teacher objects inside its `teacher` field
  List<dynamic> _teachersForCourseRaw = [];
  bool _isCoursesLoading = false;
  String? _coursesError;

  // Teacher Dashboard data
  final TeacherDashboardService _teacherDashboardService = TeacherDashboardService();
  TeacherDashboardData? _teacherDashboardData;
  bool _isTeacherDashboardLoading = false;
  String? _teacherDashboardError;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final isStudent = authProvider.user?.role.toLowerCase() == 'student';

    if (isStudent) {
      _loadCourses();
    } else {
      _loadTeacherDashboard();
    }
  }

  Future<void> _loadTeacherDashboard() async {
    setState(() {
      _isTeacherDashboardLoading = true;
      _teacherDashboardError = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final token = authProvider.token ?? '';
      final dashboardData = await _teacherDashboardService.getDashboardData(token);
      setState(() {
        _teacherDashboardData = dashboardData;
        _isTeacherDashboardLoading = false;
      });
      if (kDebugMode) {
        print('📊 Teacher Dashboard loaded: ${dashboardData.toJson()}');
      }
    } catch (e) {
      setState(() {
        _teacherDashboardError = e.toString();
        _isTeacherDashboardLoading = false;
      });
      if (kDebugMode) print('❌ Failed to load teacher dashboard: $e');
    }
  }

  Future<void> _loadCourses() async {
    setState(() {
      _isCoursesLoading = true;
      _coursesError = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final token = authProvider.token ?? '';
      final courseService = CourseService();
      final courses = await courseService.getAllCoursesRaw(token);
      // Normalize course entries so UI can rely on consistent keys
      final normalized = courses.map((raw) {
        if (raw is Map<String, dynamic>) {
          final map = Map<String, dynamic>.from(raw);
          map['resolvedCourseId'] = _resolveCourseId(map) ?? map['resolvedCourseId'];
          map['resolvedCourseName'] = _resolveCourseName(map) ?? map['resolvedCourseName'];

          // Normalize teacher object(s) to have consistent keys
          if (map['teacher'] != null) {
            if (map['teacher'] is List) {
              map['teacher'] = (map['teacher'] as List).map((t) => _normalizeTeacherMap(t)).toList();
            } else if (map['teacher'] is Map) {
              map['teacher'] = _normalizeTeacherMap(Map<String, dynamic>.from(map['teacher']));
            }
          }

          return map;
        }
        return raw;
      }).toList();
      setState(() {
        _coursesRaw = normalized;
        // Auto-select first course by index so we don't rely on possibly-missing ids
        if (_coursesRaw.isNotEmpty) {
          _selectedCourseIndex = 0;
          final first = _coursesRaw.first as Map<String, dynamic>;
          _selectedCourseId = first['resolvedCourseId'] ?? _resolveCourseId(first);
          _teachersForCourseRaw = _extractTeachersFromRawCourse(first);
        } else {
          _selectedCourseIndex = null;
          _selectedCourseId = null;
          _teachersForCourseRaw = [];
        }
        _isCoursesLoading = false;
      });

      if (kDebugMode) {
        print('📥 Loaded ${_coursesRaw.length} raw courses');
        // print first few course keys to help debugging
        for (var i = 0; i < (_coursesRaw.length > 3 ? 3 : _coursesRaw.length); i++) {
          final c = _coursesRaw[i] as Map<String, dynamic>;
          print('📘 course[$i] keys=${c.keys.toList()}');
        }
      }
    } catch (e) {
      setState(() {
        _coursesError = e.toString();
        _isCoursesLoading = false;
      });
      if (kDebugMode) print('❌ Failed to load courses: $e');
    }
  }

  void _selectRawCourse(Map<String, dynamic> course, int index) {
    setState(() {
      _selectedCourseIndex = index;
      _selectedCourseId = _resolveCourseId(course);
      _teachersForCourseRaw = _extractTeachersFromRawCourse(course);
    });
    if (kDebugMode) print('🔎 Selected course: ${_resolveCourseName(course)} (index=$index id=${_selectedCourseId})');
  }

  String? _resolveCourseId(Map<String, dynamic> c) {
    return (c['courseId'] ?? c['_id'] ?? c['id'] ?? c['course_id'])?.toString();
  }

  String? _resolveCourseName(Map<String, dynamic> c) {
    return (c['courseName'] ?? c['course_name'] ?? c['title'] ?? c['name'])?.toString();
  }

  List<dynamic> _extractTeachersFromRawCourse(Map<String, dynamic> course) {
    final rawTeacher = course['teacher'];
    if (rawTeacher == null) return [];
    List<dynamic> list = rawTeacher is List ? List<dynamic>.from(rawTeacher) : [rawTeacher];
    return _sortTeachersByRating(list);
  }

  // Sort a list of raw teacher maps by rating (descending). Teachers without rating are treated as 0.
  List<dynamic> _sortTeachersByRating(List<dynamic> teachers) {
    final copy = List<dynamic>.from(teachers);
    double parseRating(dynamic t) {
      if (t == null) return 0.0;
      if (t is Map<String, dynamic>) {
        final r = t['rating'] ?? t['avgRating'] ?? t['avg_rating'];
        if (r == null) return 0.0;
        if (r is num) return r.toDouble();
        if (r is String) return double.tryParse(r) ?? 0.0;
      }
      if (t is num) return t.toDouble();
      if (t is String) return double.tryParse(t) ?? 0.0;
      return 0.0;
    }

    copy.sort((a, b) {
      final ra = parseRating(a);
      final rb = parseRating(b);
      return rb.compareTo(ra); // descending
    });
    return copy;
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;
    final isStudent = user?.role.toLowerCase() == 'student';
    final userName = user?.name ?? 'User';
    final userRole = user?.role ?? 'Student';

    return Scaffold(
      backgroundColor: kBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(kDefaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Top Bar (Profile, Name, Logout) + Search moved into header
              _buildTopBar(context, userName, userRole, isStudent),
              const SizedBox(height: kDefaultPadding * 1.5),

              if (isStudent) ...[
                // 4. (Search moved to header) -- now show course chips directly below header
                _buildCourseChipsSection(),
                const SizedBox(height: kDefaultPadding * 1.0),

                // Teachers list for selected course
                _buildTeachersListSectionRaw(),
                const SizedBox(height: kDefaultPadding * 1.5),

                // 7. My Enrolled Courses Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'My Enrolled Courses',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: kTextColor,
                          ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const MyEnrollmentsScreen(),
                          ),
                        );
                      },
                      child: const Text('View All'),
                    ),
                  ],
                ),
                const SizedBox(height: kDefaultPadding),
                _buildMyEnrollmentsCard(context),
                const SizedBox(height: kDefaultPadding * 1.5),

                // 8. Featured Tutors Section
                Text(
                  'Featured Tutors',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: kTextColor,
                      ),
                ),
                const SizedBox(height: kDefaultPadding),
                _buildFeaturedTutorCard(context),
              ] else ...[
                // Show tutor-specific dashboard
                _buildTutorDashboard(context, user?.name ?? 'Tutor'),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, String userName, String userRole, bool isStudent) {
    // Format role for display (capitalize first letter)
    final roleDisplay = userRole.isNotEmpty
        ? (userRole[0].toUpperCase() + userRole.substring(1).toLowerCase())
        : userRole;

    return Column(
      children: [
        Row(
          children: [
            // Profile Picture
            const CircleAvatar(
              radius: 28,
              backgroundColor: Colors.white,
              child: Icon(
                Icons.person,
                size: 40,
                color: kPrimaryColor,
              ),
            ),
            const SizedBox(width: 12),
            // Welcome Message
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hi $roleDisplay $userName',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: kTextColor,
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Welcome back!',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: kTextLightColor,
                        ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            // Logout Button
            TextButton.icon(
              icon: const Icon(Icons.logout, color: kErrorColor),
              label: const Text('Logout', style: TextStyle(color: kErrorColor)),
              onPressed: () {
                // Show confirmation dialog before logging out
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Logout'),
                    content: const Text('Are you sure you want to logout?'),
                    actions: [
                      TextButton(
                        child: const Text('Cancel'),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                      TextButton(
                        child: const Text('Logout', style: TextStyle(color: kErrorColor)),
                        onPressed: () {
                          Navigator.of(ctx).pop(); // Close dialog
                          Provider.of<AuthProvider>(context, listen: false).logout();
                          // Navigate to Login screen and remove all previous routes
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(builder: (c) => const LoginScreen()),
                            (route) => false,
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
        // Only show search bar for students
        if (isStudent) ...[
          const SizedBox(height: 12),
          // Search placed inside header (read-only field that navigates to TutorListScreen)
          TextField(
            readOnly: true,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TutorListScreen(searchQuery: ''),
                ),
              );
            },
            decoration: InputDecoration(
              hintText: 'Search tutors, subjects, location...',
              prefixIcon: const Icon(Icons.search, color: kTextLightColor),
              suffixIcon: const Icon(Icons.tune, color: kTextLightColor),
              fillColor: Colors.white,
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(kDefaultBorderRadius),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCourseChipsSection() {
    if (_isCoursesLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_coursesError != null) {
      return Row(
        children: [
          Expanded(
            child: Text('Failed to load courses', style: TextStyle(color: kErrorColor)),
          ),
          TextButton.icon(
            onPressed: _loadCourses,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      );
    }
    if (_coursesRaw.isEmpty) {
      return Text('No courses available', style: TextStyle(color: kTextLightColor));
    }

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _coursesRaw.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final course = _coursesRaw[index] as Map<String, dynamic>;
          final courseName = _getCourseNameForDisplay(course);
          final selected = (_selectedCourseIndex != null && _selectedCourseIndex == index);
          if (kDebugMode) print('💠 Chip[$index]: name="$courseName" selected=$selected keys=${course.keys.toList()}');
          return ChoiceChip(
            label: Text(courseName, style: TextStyle(color: selected ? Colors.white : kTextColor)),
            selected: selected,
            onSelected: (_) {
              _selectRawCourse(course, index);
            },
            selectedColor: kPrimaryColor,
            backgroundColor: Colors.white,
            elevation: 2,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          );
        },
      ),
    );
  }

  String _getCourseNameForDisplay(Map<String, dynamic> course) {
    // prefer resolvedCourseName, then common keys, then fallback
    final names = [
      course['resolvedCourseName'],
      course['courseName'],
      course['course_name'],
      course['title'],
      course['name'],
      // sometimes nested
      (course['data'] is Map) ? (course['data']['courseName'] ?? course['data']['title']) : null,
    ];
    for (var n in names) {
      if (n != null) return n.toString();
    }
    return 'Course';
  }

  Widget _buildTeachersListSectionRaw() {
    if (_selectedCourseIndex == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Text('Select a course to see its teacher', style: TextStyle(color: kTextLightColor)),
      );
    }

    if (_teachersForCourseRaw.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Text('No teacher found for this course', style: TextStyle(color: kTextLightColor)),
      );
    }

    if (kDebugMode) {
      print('🔎 Selected course index=$_selectedCourseIndex id=$_selectedCourseId teachers=${_teachersForCourseRaw.length}');
    }

    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: _teachersForCourseRaw.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final teacher = _teachersForCourseRaw[index] as Map<String, dynamic>;
        // find associated course for demoVideo thumbnail if present
        final course = (_selectedCourseIndex != null && _selectedCourseIndex! < _coursesRaw.length) ? (_coursesRaw[_selectedCourseIndex!] as Map<String, dynamic>) : null;
        return _buildTeacherCardFromRaw(context, teacher, course);
      },
    );
  }

  Widget _buildTeacherCardFromRaw(BuildContext context, Map<String, dynamic> teacher, Map<String, dynamic>? course) {
    final profileUrl = teacher['profilePicUrl'] as String? ?? teacher['image'] as String?;
    final name = teacher['fullName'] as String? ?? 'Unknown';
    final rating = teacher['rating']?.toString() ?? teacher['avgRating']?.toString();
    final cityArea = teacher['cityArea'] as String?;
    final perHour = teacher['perHourRate'] ?? teacher['hourlyFee'] ?? course?['hourlyFee'] ?? course?['perHourRate'];
    final demoUrl = teacher['demoVideoUrl'] ?? course?['demoVideoUrl'];

    // Convert raw teacher map to UserModel - courses API now returns complete data
    UserModel teacherModel = _teacherMapToUserModel(teacher, course);

    // Debug: Log the teacher data being passed
    print('🔍 Building teacher card for: ${teacherModel.name}');
    print('   Bio: ${teacherModel.bio}');
    print('   Experience: ${teacherModel.experience}');
    print('   HourlyRate: ${teacherModel.hourlyRate}');
    print('   Board: ${teacherModel.board}');
    print('   Mode: ${teacherModel.mode}');
    print('   Subjects: ${teacherModel.subjects}');

    return InkWell(
      onTap: () {
        // Navigate directly with complete teacher data from courses API
        print('✅ Navigating to teacher profile with complete data');
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => TutorProfileScreen(tutor: teacherModel)),
        );
      },
      borderRadius: BorderRadius.circular(kDefaultBorderRadius),
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        elevation: 2,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kDefaultBorderRadius)),
        child: Padding(
          padding: const EdgeInsets.all(kDefaultPadding),
          child: Row(
            children: [
              // profile picture
              ClipRRect(
                borderRadius: BorderRadius.circular(36),
                child: profileUrl != null && profileUrl.isNotEmpty
                    ? Image.network(profileUrl, width: 72, height: 72, fit: BoxFit.cover, errorBuilder: (c,e,s)=> _getInitialsAvatar(name))
                    : _getInitialsAvatar(name),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: kTextColor)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (rating != null) ...[
                          const Icon(Icons.star, size: 14, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(rating, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: kTextLightColor)),
                          const SizedBox(width: 12),
                        ],
                        if (cityArea != null) ...[
                          const Icon(Icons.location_on, size: 14, color: kTextLightColor),
                          const SizedBox(width: 4),
                          Text(cityArea, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: kTextLightColor)),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              // price and demo thumbnail
              Column(
                children: [
                  Text(perHour != null ? 'Rs. ${perHour.toString()}' : '-', style: Theme.of(context).textTheme.titleSmall?.copyWith(color: kTextColor, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  if (demoUrl != null && demoUrl.toString().isNotEmpty)
                    Container(
                      width: 72,
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        color: Colors.grey[200],
                      ),
                      child: Image.network(demoUrl.toString(), fit: BoxFit.cover, errorBuilder: (c,e,s)=> const Icon(Icons.play_circle_outline)),
                    )
                  else
                    const SizedBox(width: 72, height: 48),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  UserModel _teacherMapToUserModel(Map<String, dynamic> t, Map<String, dynamic>? course) {
    // Debug: Log the raw teacher data received from courses API
    print('🔍 HomeTab - Raw teacher data keys: ${t.keys.toList()}');
    print('🔍 HomeTab - Raw teacher data: $t');
    if (course != null) {
      print('🔍 HomeTab - Course data keys: ${course.keys.toList()}');
    }

    final id = (t['id'] ?? t['_id'] ?? t['teacherProfileId'] ?? t['teacherId'])?.toString() ?? '';
    final email = t['email'] as String? ?? '';
    final name = t['fullName'] as String? ?? t['name'] as String? ?? t['teacherName'] as String? ?? 'Tutor';
    final role = 'tutor';
    final phone = t['phone'] as String? ?? '';
    final profilePicUrl = t['profilePicUrl'] as String? ?? t['image'] as String? ?? t['profilePic'] as String? ?? t['avatar'] as String?;
    final address = t['cityArea'] as String? ?? t['address'] as String? ?? t['location'] as String?;
    final subjects = (t['subjects'] is List)
        ? List<String>.from(t['subjects'])
        : (t['subjects'] != null
            ? [t['subjects'].toString()]
            : (t['subject'] != null
                ? [t['subject'].toString()]
                : null));
    final qualification = t['qualification'] as String? ?? t['qualifications'] as String? ?? t['education'] as String?;
    final experience = t['experience']?.toString()
        ?? t['experienceYears']?.toString()
        ?? t['yearsOfExperience']?.toString()
        ?? t['teachingExperience']?.toString();
    final hourlyRate = (t['perHourRate']
        ?? t['hourlyRate']
        ?? t['hourlyFee']
        ?? t['rate']
        ?? course?['hourlyFee']
        ?? course?['perHourRate']
        ?? course?['fee'])?.toString();
    final bio = t['bio'] as String? ?? t['about'] as String? ?? t['description'] as String? ?? t['summary'] as String?;
    final board = t['board'] as String? ?? t['boards'] as String? ?? t['curriculum'] as String?;
    final classes = (t['classes'] is List)
        ? (t['classes'] as List).map((e) => e.toString()).toList()
        : (t['grades'] is List)
            ? (t['grades'] as List).map((e) => e.toString()).toList()
            : null;
    final mode = t['mode'] as String? ?? t['teachingMode'] as String? ?? t['delivery'] as String?;
    final cityArea = t['cityArea'] as String? ?? t['city'] as String? ?? t['area'] as String? ?? address;
    final avgRating = t['rating'] != null
        ? (t['rating'] as num).toDouble()
        : (t['avgRating'] != null
            ? (t['avgRating'] as num).toDouble()
            : (t['averageRating'] != null
                ? (t['averageRating'] as num).toDouble()
                : null));
    final totalRatings = t['totalRatings'] as int? ?? t['ratingCount'] as int? ?? t['reviewCount'] as int?;

    // Debug: Log the extracted values
    print('🔍 HomeTab - Extracted values:');
    print('   ID: $id');
    print('   Name: $name');
    print('   Email: $email');
    print('   Bio: $bio');
    print('   Experience: $experience');
    print('   HourlyRate: $hourlyRate');
    print('   Board: $board');
    print('   Mode: $mode');
    print('   Classes: $classes');
    print('   Subjects: $subjects');
    print('   Qualification: $qualification');
    print('   AvgRating: $avgRating');
    print('   TotalRatings: $totalRatings');
    print('   ProfilePicUrl: $profilePicUrl');

    final userModel = UserModel(
      id: id,
      email: email,
      name: name,
      role: role,
      phone: phone,
      profilePicUrl: profilePicUrl,
      address: address,
      location: null,
      grade: null,
      subjects: subjects,
      qualification: qualification,
      experience: experience,
      hourlyRate: hourlyRate,
      bio: bio,
      board: board,
      classes: classes,
      mode: mode,
      cityArea: cityArea,
      avgRating: avgRating,
      totalRatings: totalRatings,
    );

    print('🔍 HomeTab - Final UserModel created with bio: ${userModel.bio}, experience: ${userModel.experience}');
    return userModel;
  }

  Widget _getInitialsAvatar(String name) {
    final initials = name.isNotEmpty
        ? name.trim().split(' ').map((e) => e[0]).take(2).join().toUpperCase()
        : 'U';

    return CircleAvatar(
      radius: 35,
      backgroundColor: kPrimaryColor,
      child: Text(
        initials,
        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildSubjectGrid(BuildContext context) {
    // Mock data for subjects using Material Icons
    final subjects = [
      {'name': 'English', 'icon': Icons.book_outlined},
      {'name': 'Chemistry', 'icon': Icons.science_outlined},
      {'name': 'Maths', 'icon': Icons.calculate_outlined},
      {'name': 'Physics', 'icon': Icons.bolt_outlined},
      {'name': 'Biology', 'icon': Icons.biotech_outlined},
      {'name': 'More', 'icon': Icons.more_horiz_outlined},
    ];

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(), // To be used inside SingleChildScrollView
      shrinkWrap: true,
      itemCount: subjects.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.9, // Adjust this for card height
      ),
      itemBuilder: (context, index) {
        return _buildSubjectCard(
          context,
          subjects[index]['name'] as String,
          subjects[index]['icon'] as IconData,
        );
      },
    );
  }

  Widget _buildSubjectCard(BuildContext context, String name, IconData icon) {
    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
      ),
      child: InkWell(
        onTap: () {
          // Navigate to tutor list with subject filter
          if (name == 'More') {
            // Show all tutors
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const TutorListScreen(searchQuery: ''),
              ),
            );
          } else {
            // Filter by subject
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => TutorListScreen(searchQuery: name),
              ),
            );
          }
        },
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 50, color: kPrimaryColor),
              const SizedBox(height: 12),
              Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: kTextColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturedTutorCard(BuildContext context) {
    return Card(
      elevation: 3,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
      ),
      child: InkWell(
        onTap: () {
          // Navigate to full tutor list
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const TutorListScreen(searchQuery: ''),
            ),
          );
        },
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Tutor Avatar
              CircleAvatar(
                radius: 35,
                backgroundColor: kAccentColor,
                child: const Text(
                  'MA',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Tutor Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'View All Tutors',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: kTextColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Browse 8 expert tutors',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: kTextLightColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.verified, color: kSecondaryColor, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          'All verified professionals',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: kSecondaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Arrow Icon
              const Icon(Icons.arrow_forward_ios, color: kTextLightColor, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMyEnrollmentsCard(BuildContext context) {
    return Card(
      elevation: 3,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const MyEnrollmentsScreen(),
            ),
          );
        },
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: kSecondaryColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.library_books,
                  color: kSecondaryColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My Enrolled Courses',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: kTextColor,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'View and manage your enrolled courses',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: kTextLightColor,
                          ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: kTextLightColor, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTutorDashboard(BuildContext context, String tutorName) {
    // Get dashboard data from API or use defaults
    final dashboardData = _teacherDashboardData;
    final todaysSessions = dashboardData?.todaysSessions.toString() ?? '0';
    final totalStudents = dashboardData?.totalStudents.toString() ?? '0';
    final avgRating = dashboardData?.averageRating.toStringAsFixed(1) ?? '0.0';
    final totalRatings = dashboardData?.totalRatings ?? 0;
    final currentMonthEarning = dashboardData?.currentMonthEarning ?? 0;
    final formattedEarning = currentMonthEarning >= 1000
        ? 'Rs. ${(currentMonthEarning / 1000).toStringAsFixed(1)}k'
        : 'Rs. ${currentMonthEarning.toInt()}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Welcome Message
        Text(
          'Welcome back, $tutorName!',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: kTextColor,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Here\'s your overview for today',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: kTextLightColor,
          ),
        ),
        const SizedBox(height: kDefaultPadding * 1.5),

        // Loading or Error State
        if (_isTeacherDashboardLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: CircularProgressIndicator(),
            ),
          )
        else if (_teacherDashboardError != null)
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: kErrorColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(kDefaultBorderRadius),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline, color: kErrorColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Failed to load dashboard',
                    style: TextStyle(color: kErrorColor),
                  ),
                ),
                TextButton(
                  onPressed: _loadTeacherDashboard,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),

        // Stats Cards
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.calendar_today,
                title: 'Today\'s Sessions',
                value: todaysSessions,
                color: kPrimaryColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.people,
                title: 'Total Students',
                value: totalStudents,
                color: kSecondaryColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.star,
                title: 'Rating ($totalRatings)',
                value: avgRating,
                color: Colors.amber,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.payments,
                title: 'This Month',
                value: formattedEarning,
                color: Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: kDefaultPadding * 1.5),

        // Quick Actions
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: kTextColor,
          ),
        ),
        const SizedBox(height: kDefaultPadding),
        _buildQuickActionCard(
          context,
          icon: Icons.add_circle,
          title: 'Add New Course',
          description: 'Offer a new course to students',
          color: kPrimaryColor,
          onTap: () async {
            final result = await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const AddCourseScreen(),
              ),
            );
            if (result == true) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Course added successfully!'),
                  backgroundColor: kSecondaryColor,
                ),
              );
              // Reload dashboard data after adding course
              _loadTeacherDashboard();
            }
          },
        ),
        const SizedBox(height: 12),
        _buildQuickActionCard(
          context,
          icon: Icons.school,
          title: 'My Courses',
          description: 'View and manage your courses',
          color: kSecondaryColor,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const MyCourseListScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        _buildQuickActionCard(
          context,
          icon: Icons.account_circle,
          title: 'Update Profile',
          description: 'Keep your info current',
          color: kAccentColor,
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: kTextColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: kTextLightColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
      ),
      child: InkWell(
        onTap: onTap ?? () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$title feature coming soon!')),
          );
        },
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: kTextColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: kTextLightColor,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: kTextLightColor, size: 16),
            ],
          ),
        ),
      ),
    );
  }

  Map<String, dynamic> _normalizeTeacherMap(dynamic t) {
    if (t == null) return {};
    if (t is! Map) return Map<String, dynamic>.from({});
    final m = Map<String, dynamic>.from(t as Map<String, dynamic>);

    // Map alternate id keys
    if (m['teacherProfileId'] != null && (m['id'] == null && m['_id'] == null)) {
      m['id'] = m['teacherProfileId'];
    }
    if (m['teacherId'] != null && (m['id'] == null && m['_id'] == null)) {
      m['id'] = m['teacherId'];
    }
    if (m['_id'] != null && (m['id'] == null)) m['id'] = m['_id'];

    // Normalize name fields
    if (m['fullName'] == null) {
      m['fullName'] = m['full_name'] ?? m['name'] ?? m['teacherName'] ?? m['displayName'] ?? m['username'];
    }

    // Normalize profile picture fields
    if (m['profilePicUrl'] == null) {
      m['profilePicUrl'] = m['profile_pic_url'] ?? m['avatar'] ?? m['profilePic'] ?? m['image'];
    }
    if (m['image'] == null) {
      m['image'] = m['profilePicUrl'] ?? m['profile_pic_url'] ?? m['avatar'] ?? m['profilePic'];
    }

    // Normalize rating fields
    if (m['rating'] == null) {
      m['rating'] = m['avgRating'] ?? m['averageRating'] ?? m['avg_rating'];
    }
    if (m['avgRating'] == null) {
      m['avgRating'] = m['rating'] ?? m['averageRating'] ?? m['avg_rating'];
    }

    // Normalize location fields
    if (m['cityArea'] == null) {
      m['cityArea'] = m['location'] ?? m['city'] ?? m['area'] ?? m['address'];
    }

    // Normalize rate fields
    if (m['perHourRate'] == null) {
      m['perHourRate'] = m['hourlyFee'] ?? m['hourlyRate'] ?? m['hourly_rate'] ?? m['rate'] ?? m['fee'];
    }
    if (m['hourlyFee'] == null) {
      m['hourlyFee'] = m['perHourRate'] ?? m['hourlyRate'] ?? m['hourly_rate'] ?? m['rate'] ?? m['fee'];
    }

    // Normalize experience fields
    if (m['experience'] == null) {
      m['experience'] = m['experienceYears'] ?? m['yearsOfExperience'] ?? m['teachingExperience'];
    }
    if (m['experienceYears'] == null) {
      m['experienceYears'] = m['experience'] ?? m['yearsOfExperience'] ?? m['teachingExperience'];
    }

    // Normalize bio/about fields
    if (m['bio'] == null) {
      m['bio'] = m['about'] ?? m['description'] ?? m['summary'] ?? m['profile'];
    }
    if (m['about'] == null) {
      m['about'] = m['bio'] ?? m['description'] ?? m['summary'] ?? m['profile'];
    }

    // Normalize qualification fields
    if (m['qualification'] == null) {
      m['qualification'] = m['qualifications'] ?? m['education'] ?? m['degree'];
    }

    // Normalize subject fields
    if (m['subjects'] == null && m['subject'] != null) {
      m['subjects'] = [m['subject']];
    }

    // Normalize board fields
    if (m['board'] == null) {
      m['board'] = m['boards'] ?? m['curriculum'] ?? m['syllabus'];
    }

    // Normalize mode fields
    if (m['mode'] == null) {
      m['mode'] = m['teachingMode'] ?? m['delivery'] ?? m['type'];
    }

    // Normalize class/grade fields
    if (m['classes'] == null && m['grades'] != null) {
      m['classes'] = m['grades'];
    }

    // Normalize demo video fields
    if (m['demoVideoUrl'] == null) {
      m['demoVideoUrl'] = m['demoVideo'] ?? m['demo_video_url'] ?? m['videoUrl'];
    }

    // Normalize rating count fields
    if (m['totalRatings'] == null) {
      m['totalRatings'] = m['ratingCount'] ?? m['reviewCount'] ?? m['numRatings'];
    }

    // Debug: Log the normalized teacher data
    print('🔧 Normalized teacher map keys: ${m.keys.toList()}');

    return m;
  }
}
