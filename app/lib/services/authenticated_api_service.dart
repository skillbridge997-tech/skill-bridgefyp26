import 'package:student_tutor_app/providers/auth_provider.dart';
import 'package:student_tutor_app/services/api_service.dart';

/// Wrapper around ApiService that automatically includes authentication token
/// Use this for all API calls that require authentication
class AuthenticatedApiService {
  final ApiService _apiService;
  final AuthProvider _authProvider;

  AuthenticatedApiService(this._apiService, this._authProvider);

  /// GET request with automatic token inclusion
  Future<dynamic> get(String endpoint) async {
    final token = _authProvider.token;
    if (token == null) {
      throw Exception('User not authenticated. Please login first.');
    }
    return await _apiService.get(endpoint, token: token);
  }

  /// POST request with automatic token inclusion
  Future<dynamic> post(String endpoint, Map<String, dynamic> data) async {
    final token = _authProvider.token;
    if (token == null) {
      throw Exception('User not authenticated. Please login first.');
    }
    return await _apiService.post(endpoint, data, token: token);
  }

  /// PUT request with automatic token inclusion
  Future<dynamic> put(String endpoint, Map<String, dynamic> data) async {
    final token = _authProvider.token;
    if (token == null) {
      throw Exception('User not authenticated. Please login first.');
    }
    return await _apiService.put(endpoint, data, token: token);
  }

  /// PATCH request with automatic token inclusion
  Future<dynamic> patch(String endpoint, Map<String, dynamic> data) async {
    final token = _authProvider.token;
    if (token == null) {
      throw Exception('User not authenticated. Please login first.');
    }
    return await _apiService.patch(endpoint, data, token: token);
  }

  /// DELETE request with automatic token inclusion
  Future<dynamic> delete(String endpoint) async {
    final token = _authProvider.token;
    if (token == null) {
      throw Exception('User not authenticated. Please login first.');
    }
    return await _apiService.delete(endpoint, token: token);
  }
}

