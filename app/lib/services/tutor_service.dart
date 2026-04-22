import 'package:student_tutor_app/models/user_model.dart';
import 'package:student_tutor_app/services/authenticated_api_service.dart';

/// Service for tutor-related API calls (requires authentication)
/// Note: Using UserModel for tutors. Create TutorModel if needed for tutor-specific fields.
class TutorService {
  final AuthenticatedApiService _api;

  TutorService(this._api);

  /// Search tutors with filters
  /// GET /api/tutors/search
  Future<List<UserModel>> searchTutors({
    String? subject,
    String? board,
    String? classLevel,
    String? mode,
    String? cityArea,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (subject != null) queryParams['subject'] = subject;
      if (board != null) queryParams['board'] = board;
      if (classLevel != null) queryParams['class'] = classLevel;
      if (mode != null) queryParams['mode'] = mode;
      if (cityArea != null) queryParams['cityArea'] = cityArea;

      // Build query string
      String endpoint = 'api/tutors/search';
      if (queryParams.isNotEmpty) {
        final queryString = queryParams.entries
            .map((e) => '${e.key}=${Uri.encodeComponent(e.value.toString())}')
            .join('&');
        endpoint = '$endpoint?$queryString';
      }

      final response = await _api.get(endpoint);
      final List<dynamic> tutorsList = response['tutors'];
      return tutorsList.map((json) => UserModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to search tutors: $e');
    }
  }

  /// Get tutor by ID
  /// GET /api/tutors/{id}
  Future<UserModel> getTutorById(String tutorId) async {
    try {
      final response = await _api.get('api/tutors/$tutorId');
      return UserModel.fromJson(response['tutor']);
    } catch (e) {
      throw Exception('Failed to fetch tutor: $e');
    }
  }

  /// Get all tutors (with pagination)
  /// GET /api/tutors?page=1&limit=20
  Future<Map<String, dynamic>> getAllTutors({int page = 1, int limit = 20}) async {
    try {
      final response = await _api.get('api/tutors?page=$page&limit=$limit');
      final List<dynamic> tutorsList = response['tutors'];
      return {
        'tutors': tutorsList.map((json) => UserModel.fromJson(json)).toList(),
        'total': response['total'],
        'page': response['page'],
        'totalPages': response['totalPages'],
      };
    } catch (e) {
      throw Exception('Failed to fetch tutors: $e');
    }
  }

  /// Book a session with tutor
  /// POST /api/tutors/{id}/book
  Future<void> bookSession(String tutorId, Map<String, dynamic> bookingData) async {
    try {
      await _api.post('api/tutors/$tutorId/book', bookingData);
    } catch (e) {
      throw Exception('Failed to book session: $e');
    }
  }

  /// Rate a tutor
  /// POST /api/tutors/{id}/rate
  Future<void> rateTutor(String tutorId, int rating, String? review) async {
    try {
      await _api.post('api/tutors/$tutorId/rate', {
        'rating': rating,
        'review': review,
      });
    } catch (e) {
      throw Exception('Failed to rate tutor: $e');
    }
  }

  /// Get tutor reviews
  /// GET /api/tutors/{id}/reviews
  Future<List<Map<String, dynamic>>> getTutorReviews(String tutorId) async {
    try {
      final response = await _api.get('api/tutors/$tutorId/reviews');
      return List<Map<String, dynamic>>.from(response['reviews']);
    } catch (e) {
      throw Exception('Failed to fetch reviews: $e');
    }
  }
}

