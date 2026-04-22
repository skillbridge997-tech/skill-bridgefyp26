import 'package:student_tutor_app/models/user_model.dart';
import 'package:student_tutor_app/services/authenticated_api_service.dart';

/// Service for teacher search API calls
class TeacherSearchService {
  final AuthenticatedApiService _api;

  TeacherSearchService(this._api);

  /// Search teachers with filters
  /// GET /api/teacher/search
  Future<Map<String, dynamic>> searchTeachers({
    String? cityArea,
    String? board,
    String? subject,
    String? mode,
    String? className,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      // Build query parameters
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (cityArea != null && cityArea.isNotEmpty) {
        queryParams['cityArea'] = cityArea;
      }
      if (board != null && board.isNotEmpty) {
        queryParams['board'] = board;
      }
      if (subject != null && subject.isNotEmpty) {
        queryParams['subject'] = subject;
      }
      if (mode != null && mode.isNotEmpty) {
        queryParams['mode'] = mode;
      }
      if (className != null && className.isNotEmpty) {
        queryParams['class'] = className;
      }

      // Build query string
      String endpoint = 'api/teacher/search';
      if (queryParams.isNotEmpty) {
        final queryString = queryParams.entries
            .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
            .join('&');
        endpoint = '$endpoint?$queryString';
      }

      print('🔍 Searching teachers: $endpoint');

      final response = await _api.get(endpoint);

      print('📥 Search Response: ${response.keys}');

      // Handle response format: {success, message, data: {page, limit, total, teachers}}
      if (response['data'] != null) {
        final data = response['data'];
        final teachersList = data['teachers'] as List<dynamic>;

        print('✅ Found ${teachersList.length} teachers');

        // Convert teacher data to UserModel
        final teachers = teachersList.map((json) {
          // Add id field from _id
          final teacherData = Map<String, dynamic>.from(json);
          if (teacherData['_id'] != null) {
            teacherData['id'] = teacherData['_id'];
          }
          // Debug: Log raw teacher data to see what fields are returned from API
          print('📋 Raw teacher data keys: ${teacherData.keys.toList()}');
          print('📋 Teacher: ${teacherData['fullName']} | bio: ${teacherData['bio'] ?? teacherData['about']} | board: ${teacherData['board']} | mode: ${teacherData['mode']} | hourlyFee: ${teacherData['hourlyFee']} | experience: ${teacherData['experience'] ?? teacherData['experienceYears']}');
          return UserModel.fromJson(teacherData);
        }).toList();

        return {
          'teachers': teachers,
          'page': data['page'] ?? page,
          'limit': data['limit'] ?? limit,
          'total': data['total'] ?? teachersList.length,
        };
      } else {
        throw Exception('Invalid API response format');
      }
    } catch (e) {
      print('❌ Search error: $e');
      rethrow;
    }
  }

  /// Get teacher by ID
  /// GET /api/teacher/{id}
  Future<UserModel> getTeacherById(String teacherId) async {
    try {
      final response = await _api.get('api/teacher/$teacherId');

      if (response['data'] != null) {
        final teacherData = Map<String, dynamic>.from(response['data']);
        if (teacherData['_id'] != null) {
          teacherData['id'] = teacherData['_id'];
        }
        return UserModel.fromJson(teacherData);
      } else if (response['teacher'] != null) {
        return UserModel.fromJson(response['teacher']);
      } else {
        throw Exception('Invalid API response format');
      }
    } catch (e) {
      print('❌ Get teacher error: $e');
      rethrow;
    }
  }

  /// Get full teacher profile with courses, ratings, and stats
  /// GET /api/teacher/:teacherId/profile
  /// Returns: teacher data + courses + ratings + stats
  Future<Map<String, dynamic>> getTeacherProfile(String teacherId) async {
    try {
      final response = await _api.get('api/teacher/$teacherId/profile');

      print('📥 Teacher Profile Response: $response');

      if (response['success'] != true || response['data'] == null) {
        throw Exception(response['message'] ?? 'Failed to fetch teacher profile');
      }

      final data = response['data'];

      // Parse teacher data
      final teacherData = Map<String, dynamic>.from(data);
      if (teacherData['_id'] != null) {
        teacherData['id'] = teacherData['_id'];
      }
      final teacher = UserModel.fromJson(teacherData);

      // Extract additional data
      final courses = data['courses'] as List<dynamic>? ?? [];
      final ratings = data['ratings'] as List<dynamic>? ?? [];
      final stats = {
        'avgRating': data['avgRating'] ?? data['stats']?['avgRating'] ?? 0.0,
        'totalRatings': data['totalRatings'] ?? data['stats']?['totalRatings'] ?? 0,
        'totalCourses': data['totalCourses'] ?? data['stats']?['totalCourses'] ?? courses.length,
        'totalStudents': data['totalStudents'] ?? data['stats']?['totalStudents'] ?? 0,
      };

      return {
        'teacher': teacher,
        'courses': courses,
        'ratings': ratings,
        'stats': stats,
      };
    } catch (e) {
      print('❌ Get teacher profile error: $e');
      rethrow;
    }
  }
}
