import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:student_tutor_app/utils/constants.dart';

class ApiService {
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
      print('🌐 API $method: $url');
      if (data != null) {
        print('📤 Request Data: ${json.encode(data)}');
      }
    }
  }

  // Helper method to log responses (debug mode only)
  void _logResponse(String method, int statusCode, dynamic body) {
    if (kDebugMode) {
      print('📥 API $method Response: $statusCode');
      print('📄 Response Body: $body');
    }
  }

  // Helper method to handle responses
  dynamic _handleResponse(http.Response response, String method) {
    _logResponse(method, response.statusCode, response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        return json.decode(response.body);
      } catch (e) {
        throw HttpException('Failed to parse response: ${e.toString()}');
      }
    } else {
      // Try to parse error message from response
      try {
        final errorBody = json.decode(response.body);
        final message = errorBody['message'] ?? errorBody['error'] ?? 'An error occurred';
        throw HttpException('Server error (${response.statusCode}): $message');
      } catch (e) {
        throw HttpException('Server error (${response.statusCode}): ${response.body}');
      }
    }
  }

  // POST Request
  Future<dynamic> post(String endpoint, Map<String, dynamic> data, {String? token}) async {
    final url = Uri.parse('$_baseUrl/$endpoint');
    _logRequest('POST', url.toString(), data);

    try {
      final response = await http.post(
        url,
        headers: _getHeaders(token: token),
        body: json.encode(data),
      ).timeout(
        _timeoutDuration,
        onTimeout: () {
          throw HttpException('Connection timeout. Server is not responding. URL: ${url.toString()}');
        },
      );
      return _handleResponse(response, 'POST');
    } on SocketException catch (e) {
      throw HttpException('Cannot connect to server at $_baseUrl\nError: ${e.message}\nPlease check:\n1. Server is running\n2. URL is correct\n3. Network connection');
    } on HttpException {
      rethrow;
    } on FormatException catch (e) {
      throw HttpException('Invalid data format: ${e.message}');
    } catch (e) {
      throw HttpException('Network error: ${e.toString()}');
    }
  }

  // GET Request
  Future<dynamic> get(String endpoint, {String? token}) async {
    final url = Uri.parse('$_baseUrl/$endpoint');
    _logRequest('GET', url.toString(), null);

    try {
      final response = await http.get(
        url,
        headers: _getHeaders(token: token),
      ).timeout(
        _timeoutDuration,
        onTimeout: () {
          throw HttpException('Connection timeout. Server is not responding. URL: ${url.toString()}');
        },
      );
      return _handleResponse(response, 'GET');
    } on SocketException catch (e) {
      throw HttpException('Cannot connect to server at $_baseUrl\nError: ${e.message}');
    } on HttpException {
      rethrow;
    } catch (e) {
      throw HttpException('Network error: ${e.toString()}');
    }
  }

  // PUT Request
  Future<dynamic> put(String endpoint, Map<String, dynamic> data, {String? token}) async {
    final url = Uri.parse('$_baseUrl/$endpoint');
    _logRequest('PUT', url.toString(), data);

    try {
      final response = await http.put(
        url,
        headers: _getHeaders(token: token),
        body: json.encode(data),
      ).timeout(
        _timeoutDuration,
        onTimeout: () {
          throw HttpException('Connection timeout. Server is not responding.');
        },
      );
      return _handleResponse(response, 'PUT');
    } on SocketException catch (e) {
      throw HttpException('Cannot connect to server: ${e.message}');
    } on HttpException {
      rethrow;
    } catch (e) {
      throw HttpException('Network error: ${e.toString()}');
    }
  }

  // DELETE Request
  Future<dynamic> delete(String endpoint, {String? token}) async {
    final url = Uri.parse('$_baseUrl/$endpoint');
    _logRequest('DELETE', url.toString(), null);

    try {
      final response = await http.delete(
        url,
        headers: _getHeaders(token: token),
      ).timeout(
        _timeoutDuration,
        onTimeout: () {
          throw HttpException('Connection timeout. Server is not responding.');
        },
      );
      return _handleResponse(response, 'DELETE');
    } on SocketException catch (e) {
      throw HttpException('Cannot connect to server: ${e.message}');
    } on HttpException {
      rethrow;
    } catch (e) {
      throw HttpException('Network error: ${e.toString()}');
    }
  }

  // PATCH Request
  Future<dynamic> patch(String endpoint, Map<String, dynamic> data, {String? token}) async {
    final url = Uri.parse('$_baseUrl/$endpoint');
    _logRequest('PATCH', url.toString(), data);

    try {
      final response = await http.patch(
        url,
        headers: _getHeaders(token: token),
        body: json.encode(data),
      ).timeout(
        _timeoutDuration,
        onTimeout: () {
          throw HttpException('Connection timeout. Server is not responding.');
        },
      );
      return _handleResponse(response, 'PATCH');
    } on SocketException catch (e) {
      throw HttpException('Cannot connect to server: ${e.message}');
    } on HttpException {
      rethrow;
    } catch (e) {
      throw HttpException('Network error: ${e.toString()}');
    }
  }
}