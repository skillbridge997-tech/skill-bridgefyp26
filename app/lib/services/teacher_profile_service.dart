import 'package:student_tutor_app/services/authenticated_api_service.dart';

/// Service for teacher profile operations
class TeacherProfileService {
  final AuthenticatedApiService _api;

  TeacherProfileService(this._api);

  /// Update teacher profile
   /// PUT /api/teacher/:teacherId/profile
  Future<Map<String, dynamic>> updateProfile({
    required String teacherId,
    String? fullName,
    String? phone,
    String? address,
    String? cityArea,
    String? board,
    List<String>? subjects,
    List<String>? classes,
    String? mode,
    String? qualification,
    String? about,
    int? hourlyFee,
    int? offlineFee,
    int? onlineFee,
    int? packageFee,
    int? creditHours,
    int? experienceYears,
    String? image,
  }) async {
    try {
      final body = <String, dynamic>{};

      // Add all fields if provided
      if (fullName != null && fullName.isNotEmpty) body['fullName'] = fullName;
      if (phone != null && phone.isNotEmpty) body['phone'] = phone;
      if (address != null && address.isNotEmpty) body['address'] = address;
      if (cityArea != null && cityArea.isNotEmpty) body['cityArea'] = cityArea;
      if (board != null && board.isNotEmpty) body['board'] = board;
      if (subjects != null && subjects.isNotEmpty) body['subjects'] = subjects;
      if (classes != null && classes.isNotEmpty) body['classes'] = classes;
      if (mode != null && mode.isNotEmpty) body['mode'] = mode;
      if (qualification != null && qualification.isNotEmpty) body['qualification'] = qualification;
      if (about != null && about.isNotEmpty) body['about'] = about;
      if (hourlyFee != null) body['hourlyFee'] = hourlyFee;
      if (offlineFee != null) body['offlineFee'] = offlineFee;
      if (onlineFee != null) body['onlineFee'] = onlineFee;
      if (packageFee != null) body['packageFee'] = packageFee;
      if (creditHours != null) body['creditHours'] = creditHours;
      if (experienceYears != null) body['experienceYears'] = experienceYears;
      if (image != null && image.isNotEmpty) body['image'] = image;

      print('🔄 Updating teacher profile...');
      print('📤 Request body: $body');

      // Updated endpoint to match backend: /api/teacher/:teacherId/profile
      final response = await _api.put(
        'api/teacher/$teacherId/profile',
        body,
      );

      print('📥 Profile update response: $response');

      if (response['success'] == true) {
        print('✅ Profile updated successfully');
        return response;
      } else {
        throw Exception(response['message'] ?? 'Failed to update profile');
      }
    } catch (e) {
      print('❌ Profile update error: $e');
      rethrow;
    }
  }
}
