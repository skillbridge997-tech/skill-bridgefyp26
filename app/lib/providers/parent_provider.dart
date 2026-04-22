import 'package:flutter/material.dart';
import 'package:student_tutor_app/services/parent_service.dart';

class ParentProvider with ChangeNotifier {
  final ParentService _parentService;

  ParentProvider(this._parentService);

  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic>? _dashboardData;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get dashboardData => _dashboardData;

  List<dynamic> get children => _dashboardData?['children'] ?? [];

  Future<void> fetchDashboardData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _dashboardData = await _parentService.getParentDashboard();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
