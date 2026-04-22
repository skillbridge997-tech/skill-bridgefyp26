import 'package:flutter/material.dart';

class RegistrationProvider with ChangeNotifier {
  String _userType = 'student'; // Default to student
  Map<String, dynamic>? _registrationData;
  String? _pendingEmail;

  String get userType => _userType;
  Map<String, dynamic>? get registrationData => _registrationData;
  String? get pendingEmail => _pendingEmail;

  void setUserType(String type) {
    if (_userType != type) {
      _userType = type;
      notifyListeners();
    }
  }

  // Store registration data for OTP verification
  void setRegistrationData(String email, Map<String, dynamic> data) {
    _pendingEmail = email;
    _registrationData = data;
    notifyListeners();
  }

  // Clear registration data after successful verification
  void clearRegistrationData() {
    _registrationData = null;
    _pendingEmail = null;
    notifyListeners();
  }

  // Check if there's pending registration
  bool hasPendingRegistration() {
    return _registrationData != null && _pendingEmail != null;
  }
}