import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:student_tutor_app/utils/constants.dart';

class TeacherDashboardData {
  final double averageRating;
  final int totalRatings;
  final int totalStudents;
  final int totalCourses;
  final int todaysSessions;
  final double currentMonthEarning;
  final double totalEarning;

  TeacherDashboardData({
    required this.averageRating,
    required this.totalRatings,
    required this.totalStudents,
    required this.totalCourses,
    required this.todaysSessions,
    required this.currentMonthEarning,
    required this.totalEarning,
  });

  factory TeacherDashboardData.fromJson(Map<String, dynamic> json) {
    return TeacherDashboardData(
      averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0.0,
      totalRatings: (json['totalRatings'] as num?)?.toInt() ?? 0,
      totalStudents: (json['totalStudents'] as num?)?.toInt() ?? 0,
      totalCourses: (json['totalCourses'] as num?)?.toInt() ?? 0,
      todaysSessions: (json['todaysSessions'] as num?)?.toInt() ?? 0,
      currentMonthEarning: (json['currentMonthEarning'] as num?)?.toDouble() ?? 0.0,
      totalEarning: (json['totalEarning'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'averageRating': averageRating,
      'totalRatings': totalRatings,
      'totalStudents': totalStudents,
      'totalCourses': totalCourses,
      'todaysSessions': todaysSessions,
      'currentMonthEarning': currentMonthEarning,
      'totalEarning': totalEarning,
    };
  }
}

class TeacherDashboardService {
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
  void _logRequest(String method, String url) {
    if (kDebugMode) {
      print('🌐 Teacher Dashboard API $method: $url');
    }
  }

  // Helper method to log responses (debug mode only)
  void _logResponse(String method, int statusCode, dynamic body) {
    if (kDebugMode) {
      print('📥 Teacher Dashboard API $method Response: $statusCode');
      print('📄 Response Body: $body');
    }
  }

  /// Get teacher dashboard data
  /// GET /api/teacher/dashboard
  Future<TeacherDashboardData> getDashboardData(String token) async {
    final url = Uri.parse('$_baseUrl/api/teacher/dashboard');
    _logRequest('GET', url.toString());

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
        return TeacherDashboardData.fromJson(data);
      } else {
        final error = json.decode(response.body);
        throw HttpException(
          error['message'] ?? 'Failed to fetch dashboard data',
        );
      }
    } on SocketException {
      throw HttpException('No internet connection. Please check your network.');
    } on http.ClientException {
      throw HttpException('Network error. Please try again.');
    } catch (e) {
      if (e is HttpException) rethrow;
      throw HttpException('Failed to fetch dashboard data: ${e.toString()}');
    }
  }
}

