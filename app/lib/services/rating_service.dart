import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:student_tutor_app/models/rating_model.dart';
import 'package:student_tutor_app/utils/constants.dart';

/// Response model for teacher ratings with stats
class TeacherRatingsResponse {
  final double averageRating;
  final int totalRatings;
  final List<RatingModel> ratings;

  TeacherRatingsResponse({
    required this.averageRating,
    required this.totalRatings,
    required this.ratings,
  });

  factory TeacherRatingsResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    final ratingsData = data['ratings'] ?? [];

    return TeacherRatingsResponse(
      averageRating: (data['averageRating'] as num?)?.toDouble() ?? 0.0,
      totalRatings: (data['totalRatings'] as num?)?.toInt() ?? 0,
      ratings: (ratingsData as List)
          .map((rating) => RatingModel.fromJson(rating))
          .toList(),
    );
  }
}

class RatingService {
  final String _baseUrl = kApiBaseUrl;
  static const Duration _timeoutDuration = Duration(seconds: 30);

  // Helper method for headers
  Map<String, String> _getHeaders({String? token}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // Helper method to log requests (debug mode only)
  void _logRequest(String method, String url, Map<String, dynamic>? data) {
    if (kDebugMode) {
      print('🌐 Rating API $method: $url');
      if (data != null) {
        print('📤 Request Data: ${json.encode(data)}');
      }
    }
  }

  // Helper method to log responses (debug mode only)
  void _logResponse(String method, int statusCode, dynamic body) {
    if (kDebugMode) {
      print('📥 Rating API $method Response: $statusCode');
      print('📄 Response Body: $body');
    }
  }

  /// Submit a rating for a teacher
  /// POST /api/ratings
  Future<RatingModel> submitRating({
    required String token,
    required String teacherId,
    required int rating,
    String? comment,
  }) async {
    final url = Uri.parse('$_baseUrl/api/ratings');
    final data = {
      'teacherId': teacherId,
      'rating': rating,
      'comment': comment ?? '',
    };

    _logRequest('POST', url.toString(), data);

    try {
      final response = await http
          .post(
            url,
            headers: _getHeaders(token: token),
            body: json.encode(data),
          )
          .timeout(_timeoutDuration);

      _logResponse('POST', response.statusCode, response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = json.decode(response.body);
        final ratingData = responseData['data'] ?? responseData;
        return RatingModel.fromJson(ratingData);
      } else {
        final error = json.decode(response.body);
        throw HttpException(
          error['message'] ?? 'Failed to submit rating',
        );
      }
    } on SocketException {
      throw HttpException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw HttpException('Network error. Please try again.');
    } catch (e) {
      if (e is HttpException) rethrow;
      throw HttpException('Failed to submit rating: ${e.toString()}');
    }
  }

  /// Update a rating
  /// PUT /api/ratings/:ratingId
  Future<RatingModel> updateRating({
    required String token,
    required String ratingId,
    required int rating,
    String? comment,
  }) async {
    final url = Uri.parse('$_baseUrl/api/ratings/$ratingId');
    final data = {
      'rating': rating,
      'comment': comment ?? '',
    };

    _logRequest('PUT', url.toString(), data);

    try {
      final response = await http
          .put(
            url,
            headers: _getHeaders(token: token),
            body: json.encode(data),
          )
          .timeout(_timeoutDuration);

      _logResponse('PUT', response.statusCode, response.body);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final ratingData = responseData['data'] ?? responseData;
        return RatingModel.fromJson(ratingData);
      } else {
        final error = json.decode(response.body);
        throw HttpException(
          error['message'] ?? 'Failed to update rating',
        );
      }
    } on SocketException {
      throw HttpException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw HttpException('Network error. Please try again.');
    } catch (e) {
      if (e is HttpException) rethrow;
      throw HttpException('Failed to update rating: ${e.toString()}');
    }
  }

  /// Delete a rating
  /// DELETE /api/ratings/:ratingId
  Future<void> deleteRating({
    required String token,
    required String ratingId,
  }) async {
    final url = Uri.parse('$_baseUrl/api/ratings/$ratingId');
    _logRequest('DELETE', url.toString(), null);

    try {
      final response = await http
          .delete(
            url,
            headers: _getHeaders(token: token),
          )
          .timeout(_timeoutDuration);

      _logResponse('DELETE', response.statusCode, response.body);

      if (response.statusCode != 200) {
        final error = json.decode(response.body);
        throw HttpException(
          error['message'] ?? 'Failed to delete rating',
        );
      }
    } on SocketException {
      throw HttpException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw HttpException('Network error. Please try again.');
    } catch (e) {
      if (e is HttpException) rethrow;
      throw HttpException('Failed to delete rating: ${e.toString()}');
    }
  }

  /// Get all ratings for a specific teacher with stats
  /// GET /api/ratings/teacher/:teacherId
  Future<TeacherRatingsResponse> getTeacherRatingsWithStats(String teacherId, {String? token}) async {
    final url = Uri.parse('$_baseUrl/api/ratings/teacher/$teacherId');
    _logRequest('GET', url.toString(), null);

    try {
      final response = await http
          .get(
            url,
            headers: _getHeaders(token: token),
          )
          .timeout(_timeoutDuration);

      _logResponse('GET', response.statusCode, response.body);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return TeacherRatingsResponse.fromJson(responseData);
      } else {
        final error = json.decode(response.body);
        throw HttpException(
          error['message'] ?? 'Failed to fetch ratings',
        );
      }
    } on SocketException {
      throw HttpException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw HttpException('Network error. Please try again.');
    } catch (e) {
      if (e is HttpException) rethrow;
      throw HttpException('Failed to fetch ratings: ${e.toString()}');
    }
  }

  /// Get all ratings for a specific teacher (legacy - returns just list)
  /// GET /api/ratings/teacher/:teacherId
  Future<List<RatingModel>> getTeacherRatings(String teacherId, {String? token}) async {
    final result = await getTeacherRatingsWithStats(teacherId, token: token);
    return result.ratings;
  }

  /// Get my rating for a specific teacher
  /// GET /api/ratings/my/teacher/:teacherId
  Future<RatingModel?> getMyRatingForTeacher({
    required String token,
    required String teacherId,
  }) async {
    final url = Uri.parse('$_baseUrl/api/ratings/my/teacher/$teacherId');
    _logRequest('GET', url.toString(), null);

    try {
      final response = await http
          .get(
            url,
            headers: _getHeaders(token: token),
          )
          .timeout(_timeoutDuration);

      _logResponse('GET', response.statusCode, response.body);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final data = responseData['data'];
        if (data != null && data is Map<String, dynamic>) {
          return RatingModel.fromJson(data);
        }
        return null;
      } else if (response.statusCode == 404) {
        // No rating found
        return null;
      } else {
        final error = json.decode(response.body);
        throw HttpException(
          error['message'] ?? 'Failed to fetch your rating',
        );
      }
    } on SocketException {
      throw HttpException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw HttpException('Network error. Please try again.');
    } catch (e) {
      if (e is HttpException) rethrow;
      // Return null for any error (treating as no rating)
      if (kDebugMode) print('❌ Error fetching my rating: $e');
      return null;
    }
  }

  /// Get all my ratings
  /// GET /api/ratings/my
  Future<List<RatingModel>> getMyRatings({required String token}) async {
    final url = Uri.parse('$_baseUrl/api/ratings/my');
    _logRequest('GET', url.toString(), null);

    try {
      final response = await http
          .get(
            url,
            headers: _getHeaders(token: token),
          )
          .timeout(_timeoutDuration);

      _logResponse('GET', response.statusCode, response.body);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final ratingsData = responseData['data'] ?? [];

        if (ratingsData is List) {
          return ratingsData
              .map((rating) => RatingModel.fromJson(rating))
              .toList();
        }
        return [];
      } else {
        final error = json.decode(response.body);
        throw HttpException(
          error['message'] ?? 'Failed to fetch your ratings',
        );
      }
    } on SocketException {
      throw HttpException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw HttpException('Network error. Please try again.');
    } catch (e) {
      if (e is HttpException) rethrow;
      throw HttpException('Failed to fetch your ratings: ${e.toString()}');
    }
  }

  /// Check if current student has already rated a teacher
  /// GET /api/ratings/check/:teacherId
  Future<bool> hasStudentRatedTeacher({
    required String token,
    required String teacherId,
  }) async {
    final url = Uri.parse('$_baseUrl/api/ratings/check/$teacherId');
    _logRequest('GET', url.toString(), null);

    try {
      final response = await http
          .get(
            url,
            headers: _getHeaders(token: token),
          )
          .timeout(_timeoutDuration);

      _logResponse('GET', response.statusCode, response.body);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final data = responseData['data'] ?? responseData;
        return data['hasRated'] ?? false;
      } else {
        // If endpoint doesn't exist or error, assume not rated
        return false;
      }
    } catch (e) {
      if (kDebugMode) print('❌ Error checking rating status: $e');
      return false;
    }
  }

  /// Check if student is enrolled in any of teacher's courses
  /// GET /api/student/enrolled-with/:teacherId
  Future<bool> isStudentEnrolledWithTeacher({
    required String token,
    required String teacherId,
  }) async {
    final url = Uri.parse('$_baseUrl/api/student/enrolled-with/$teacherId');
    _logRequest('GET', url.toString(), null);

    try {
      final response = await http
          .get(
            url,
            headers: _getHeaders(token: token),
          )
          .timeout(_timeoutDuration);

      _logResponse('GET', response.statusCode, response.body);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final data = responseData['data'] ?? responseData;
        return data['isEnrolled'] ?? false;
      } else {
        // If endpoint doesn't exist, return false
        return false;
      }
    } catch (e) {
      if (kDebugMode) print('❌ Error checking enrollment status: $e');
      return false;
    }
  }
}

