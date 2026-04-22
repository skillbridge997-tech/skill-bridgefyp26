import 'package:student_tutor_app/models/user_model.dart';
import 'package:student_tutor_app/services/authenticated_api_service.dart';

class ParentService {
  final AuthenticatedApiService _api;

  ParentService(this._api);

  /// Get parent dashboard data (children + enrollments)
  /// GET /api/parent/dashboard
  Future<Map<String, dynamic>> getParentDashboard() async {
    try {
      final response = await _api.get('api/parent/dashboard');
      if (response['success'] == true) {
        return response['data'];
      } else {
        throw Exception(response['message'] ?? 'Failed to fetch parent dashboard');
      }
    } catch (e) {
      throw Exception('Failed to fetch parent dashboard: $e');
    }
  }
}
