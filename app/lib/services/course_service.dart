import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:student_tutor_app/models/course_model.dart';
import 'package:student_tutor_app/utils/constants.dart';

class CourseService {
  final String _baseUrl = kApiBaseUrl;
  static const Duration _timeoutDuration = Duration(seconds: 30);

  // Helper method for headers
  Map<String, String> _getHeaders({String? token}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null && token.trim().isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // Helper method to log requests (debug mode only)
  void _logRequest(String method, String url, Map<String, dynamic>? data) {
    if (kDebugMode) {
      print('🌐 Course API $method: $url');
      if (data != null) {
        print('📤 Request Data: ${json.encode(data)}');
      }
    }
  }

  // Helper method to log responses (debug mode only)
  void _logResponse(String method, int statusCode, dynamic body) {
    if (kDebugMode) {
      print('📥 Course API $method Response: $statusCode');
      print('📄 Response Body: $body');
    }
  }

  /// Add a new course for a teacher
  Future<CourseModel> addCourse(String token, CourseModel course) async {
    final url = Uri.parse('$_baseUrl/api/teacher/courses');
    _logRequest('POST', url.toString(), course.toApiJson());

    try {
      final response = await http
          .post(
            url,
            headers: _getHeaders(token: token),
            body: json.encode(course.toApiJson()),
          )
          .timeout(_timeoutDuration);

      _logResponse('POST', response.statusCode, response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        // Handle both direct course object and wrapped response
        final courseData = data['course'] ?? data['data'] ?? data;
        return CourseModel.fromJson(courseData);
      } else {
        final error = json.decode(response.body);
        throw HttpException(
          error['message'] ?? 'Failed to add course',
        );
      }
    } on SocketException {
      throw HttpException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw HttpException('Network error. Please try again.');
    } catch (e) {
      if (e is HttpException) rethrow;
      throw HttpException('Failed to add course: ${e.toString()}');
    }
  }

  /// Get all courses for a teacher
  Future<List<CourseModel>> getTeacherCourses(String token) async {
    final url = Uri.parse('$_baseUrl/api/teacher/my-courses');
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
        final data = json.decode(response.body);
        // Handle different response structures
        final coursesData = data['courses'] ?? data['data'] ?? data;

        if (coursesData is List) {
          return coursesData
              .map((course) => CourseModel.fromJson(course))
              .toList();
        }
        return [];
      } else {
        final error = json.decode(response.body);
        throw HttpException(
          error['message'] ?? 'Failed to fetch courses',
        );
      }
    } on SocketException {
      throw HttpException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw HttpException('Network error. Please try again.');
    } catch (e) {
      if (e is HttpException) rethrow;
      throw HttpException('Failed to fetch courses: ${e.toString()}');
    }
  }

  /// Update an existing course
  Future<CourseModel> updateCourse(
      String token, String courseId, CourseModel course) async {
    final url = Uri.parse('$_baseUrl/api/teacher/courses/$courseId');
    _logRequest('PUT', url.toString(), course.toApiJson());

    try {
      final response = await http
          .put(
            url,
            headers: _getHeaders(token: token),
            body: json.encode(course.toApiJson()),
          )
          .timeout(_timeoutDuration);

      _logResponse('PUT', response.statusCode, response.body);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final courseData = data['course'] ?? data['data'] ?? data;
        return CourseModel.fromJson(courseData);
      } else {
        final error = json.decode(response.body);
        throw HttpException(
          error['message'] ?? 'Failed to update course',
        );
      }
    } on SocketException {
      throw HttpException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw HttpException('Network error. Please try again.');
    } catch (e) {
      if (e is HttpException) rethrow;
      throw HttpException('Failed to update course: ${e.toString()}');
    }
  }

  /// Delete a course
  Future<void> deleteCourse(String token, String courseId) async {
    final url = Uri.parse('$_baseUrl/api/teacher/courses/$courseId');
    _logRequest('DELETE', url.toString(), null);

    try {
      final response = await http
          .delete(
            url,
            headers: _getHeaders(token: token),
          )
          .timeout(_timeoutDuration);

      _logResponse('DELETE', response.statusCode, response.body);

      if (response.statusCode != 200 && response.statusCode != 204) {
        final error = json.decode(response.body);
        throw HttpException(
          error['message'] ?? 'Failed to delete course',
        );
      }
    } on SocketException {
      throw HttpException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw HttpException('Network error. Please try again.');
    } catch (e) {
      if (e is HttpException) rethrow;
      throw HttpException('Failed to delete course: ${e.toString()}');
    }
  }

  /// Get all available courses (for students to browse)
  Future<List<CourseModel>> getAllCourses(String token) async {
    final url = Uri.parse('$_baseUrl/api/courses');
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
        final data = json.decode(response.body);
        final coursesData = data['courses'] ?? data['data'] ?? data;

        if (coursesData is List) {
          return coursesData
              .map((course) => CourseModel.fromJson(course))
              .toList();
        }
        return [];
      } else {
        final error = json.decode(response.body);
        throw HttpException(
          error['message'] ?? 'Failed to fetch courses',
        );
      }
    } on SocketException {
      throw HttpException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw HttpException('Network error. Please try again.');
    } catch (e) {
      if (e is HttpException) rethrow;
      throw HttpException('Failed to fetch courses: ${e.toString()}');
    }
  }

  /// Get raw courses JSON (returns List<dynamic>) — preserves original getAllCourses behavior
  Future<List<dynamic>> getAllCoursesRaw(String? token) async {
    final url = Uri.parse('$_baseUrl/api/courses');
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
        final data = json.decode(response.body);
        final coursesData = data['data'] ?? data['courses'] ?? data;

        if (coursesData is List) {
          return coursesData;
        }
        return [];
      } else {
        final error = json.decode(response.body);
        throw HttpException(
          error['message'] ?? 'Failed to fetch courses',
        );
      }
    } on SocketException {
      throw HttpException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw HttpException('Network error. Please try again.');
    } catch (e) {
      if (e is HttpException) rethrow;
      throw HttpException('Failed to fetch courses: ${e.toString()}');
    }
  }
}
