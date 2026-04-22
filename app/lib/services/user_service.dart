import 'package:student_tutor_app/models/user_model.dart';
import 'package:student_tutor_app/services/authenticated_api_service.dart';

/// Service for user-related API calls (requires authentication)
class UserService {
  final AuthenticatedApiService _api;

  UserService(this._api);

  /// Get current user profile
  /// GET /api/user/profile
  Future<UserModel> getProfile() async {
    try {
      final response = await _api.get('api/user/profile');
      return UserModel.fromJson(response['user']);
    } catch (e) {
      throw Exception('Failed to fetch user profile: $e');
    }
  }

  /// Update user profile
  /// PUT /api/user/profile
  Future<UserModel> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await _api.put('api/user/profile', data);
      return UserModel.fromJson(response['user']);
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  /// Get user by ID
  /// GET /api/user/{id}
  Future<UserModel> getUserById(String userId) async {
    try {
      final response = await _api.get('api/user/$userId');
      return UserModel.fromJson(response['user']);
    } catch (e) {
      throw Exception('Failed to fetch user: $e');
    }
  }

  /// Upload profile picture
  /// POST /api/user/profile/image
  Future<String> uploadProfileImage(Map<String, dynamic> imageData) async {
    try {
      final response = await _api.post('api/user/profile/image', imageData);
      return response['imageUrl'];
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  /// Change password
  /// POST /api/user/change-password
  Future<void> changePassword(String oldPassword, String newPassword) async {
    try {
      await _api.post('api/user/change-password', {
        'oldPassword': oldPassword,
        'newPassword': newPassword,
      });
    } catch (e) {
      throw Exception('Failed to change password: $e');
    }
  }
}

