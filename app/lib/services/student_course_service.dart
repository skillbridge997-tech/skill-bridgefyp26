import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:student_tutor_app/models/course_model.dart';
import 'package:student_tutor_app/models/enrollment_model.dart';
import 'package:student_tutor_app/utils/constants.dart';

class StudentCourseService {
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
      print('🌐 Student Course API $method: $url');
      if (data != null) {
        print('📤 Request Data: ${json.encode(data)}');
      }
    }
  }

  // Helper method to log responses (debug mode only)
  void _logResponse(String method, int statusCode, dynamic body) {
    if (kDebugMode) {
      print('📥 Student Course API $method Response: $statusCode');
      print('📄 Response Body: $body');
    }
  }

  /// Get all available courses for students
  Future<List<CourseModel>> getAllCourses(String token) async {
    final url = Uri.parse('$_baseUrl/api/student/courses');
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

  /// Enroll in a course
  Future<EnrollmentModel> enrollInCourse(String token, String courseId) async {
    final url = Uri.parse('$_baseUrl/api/student/courses/$courseId/enroll');
    _logRequest('POST', url.toString(), null);

    try {
      final response = await http
          .post(
            url,
            headers: _getHeaders(token: token),
          )
          .timeout(_timeoutDuration);

      _logResponse('POST', response.statusCode, response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        final enrollmentData = data['enrollment'] ?? data['data'] ?? data;
        return EnrollmentModel.fromJson(enrollmentData);
      } else {
        final error = json.decode(response.body);
        throw HttpException(
          error['message'] ?? 'Failed to enroll in course',
        );
      }
    } on SocketException {
      throw HttpException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw HttpException('Network error. Please try again.');
    } catch (e) {
      if (e is HttpException) rethrow;
      throw HttpException('Failed to enroll: ${e.toString()}');
    }
  }

  /// Get student's enrolled courses
  Future<List<EnrollmentModel>> getMyEnrollments(String token) async {
    final url = Uri.parse('$_baseUrl/api/student/my/enrollments');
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
        final enrollmentsData = data['enrollments'] ?? data['data'] ?? data;

        if (enrollmentsData is List) {
          return enrollmentsData
              .map((enrollment) => EnrollmentModel.fromJson(enrollment))
              .toList();
        }
        return [];
      } else {
        final error = json.decode(response.body);
        throw HttpException(
          error['message'] ?? 'Failed to fetch enrollments',
        );
      }
    } on SocketException {
      throw HttpException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw HttpException('Network error. Please try again.');
    } catch (e) {
      if (e is HttpException) rethrow;
      throw HttpException('Failed to fetch enrollments: ${e.toString()}');
    }
  }
}

