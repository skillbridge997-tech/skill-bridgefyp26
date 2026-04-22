import 'package:flutter/material.dart';
import 'package:student_tutor_app/models/user_model.dart';
import 'package:student_tutor_app/services/auth_service.dart';
import 'package:student_tutor_app/utils/constants.dart';

enum AuthStatus { uninitialized, authenticated, authenticating, unauthenticated }

class AuthProvider with ChangeNotifier {
  final AuthService _authService;

  AuthStatus _status = AuthStatus.uninitialized;
  UserModel? _user;
  String? _token;
  String? _errorMessage;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get token => _token;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  AuthProvider(this._authService) {
    tryAutoLogin();
  }

  Future<void> tryAutoLogin() async {
    print('🔐 AuthProvider: Starting auto-login check...');
    print('🔐 Bypass mode: $kBypassApiMode');

    _status = AuthStatus.authenticating;
    notifyListeners();

    if (kBypassApiMode) {
      print('🔐 Using bypass mode...');
      // Bypass mode: Try to get user from local storage
      final localUser = await _authService.getLocalUser();
      if (localUser != null) {
        print('✅ Bypass mode: User found - ${localUser.name}');
        _user = localUser;
        _token = 'bypass_token';
        _status = AuthStatus.authenticated;
      } else {
        print('❌ Bypass mode: No user found');
        _status = AuthStatus.unauthenticated;
      }
    } else {
      print('🔐 Using API mode...');
      // API mode: Try to get token and user data from storage
      final authData = await _authService.tryAutoLogin();

      if (authData == null) {
        print('❌ API mode: No auth data found');
        _status = AuthStatus.unauthenticated;
      } else {
        try {
          _token = authData['token'];
          print('✅ API mode: Token retrieved');

          // Get user data from storage (saved during login/registration)
          final user = await _authService.getLocalUser();
          if (user != null && _token != null) {
            print('✅ API mode: User data loaded - ${user.name} (${user.role})');
            _user = user;
            _status = AuthStatus.authenticated;
            print('✅ Auto-login successful!');
          } else {
            print('❌ API mode: User data is null');
            _status = AuthStatus.unauthenticated;
          }
        } catch (e) {
          print('❌ API mode: Error loading user - $e');
          _status = AuthStatus.unauthenticated;
        }
      }
    }
    notifyListeners();
    print('🔐 Auto-login check complete. Status: $_status');
  }

  Future<bool> login(String email, String password) async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();

    try {
      // Use bypass mode or API based on configuration
      if (kBypassApiMode) {
        await bypassLogin(email, 'User');
        return true;
      } else {
        final authData = await _authService.login(email, password);
        _user = authData['user'];
        _token = authData['token'];
        _status = AuthStatus.authenticated;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<bool> registerStudent(Map<String, dynamic> data) async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();

    try {
      // Use bypass mode or API based on configuration
      if (kBypassApiMode) {
        return await bypassRegisterStudent(data);
      } else {
        // Registration now only sends OTP, doesn't authenticate
        final response = await _authService.registerStudent(data);

        // Don't set user or token here - only after OTP verification
        _status = AuthStatus.unauthenticated; // Still unauthenticated until OTP verified
        notifyListeners();

        return response['success'] == true;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<bool> registerTutor(Map<String, dynamic> data) async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();

    try {
      // Use bypass mode or API based on configuration
      if (kBypassApiMode) {
        return await bypassRegisterTutor(data);
      } else {
        // Registration now only sends OTP, doesn't authenticate
        final response = await _authService.registerTutor(data);

        // Don't set user or token here - only after OTP verification
        _status = AuthStatus.unauthenticated; // Still unauthenticated until OTP verified
        notifyListeners();

        return response['success'] == true;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  // Verify OTP and complete authentication
  Future<bool> verifyOtp(Map<String, dynamic> data) async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();

    try {
      final authData = await _authService.verifyOtp(data);
      _user = authData['user'];
      _token = authData['token'];
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _status = AuthStatus.unauthenticated;
    _user = null;
    _token = null;
    await _authService.logout();
    notifyListeners();
  }

  // Update user data after profile edit
  void updateUser(UserModel updatedUser) {
    _user = updatedUser;
    _authService.saveLocalUser(updatedUser);
    notifyListeners();
  }

  /// Authenticate app with a locally constructed user (no token from server).
  /// This is used when registration succeeds but server doesn't return a token
  /// — we create a local/bypass session so the UI can navigate to dashboard.
  Future<void> authenticateWithLocalUser(UserModel user, {String? token}) async {
    _user = user;
    _token = token ?? 'bypass_token_${DateTime.now().millisecondsSinceEpoch}';
    _status = AuthStatus.authenticated;
    // persist locally
    await _authService.saveLocalUser(user);
    notifyListeners();
  }

  // Bypass methods for local testing without API
  Future<void> bypassLogin(String email, String name) async {
    _status = AuthStatus.authenticating;
    notifyListeners();

    // Check if user data exists in local storage
    final localUser = await _authService.getLocalUser();

    if (localUser != null) {
      _user = localUser;
    } else {
      // Create a default user
      _user = UserModel(
        id: '1',
        name: name,
        email: email,
        role: 'student',
        phone: '',
      );
    }

    _token = 'bypass_token_${DateTime.now().millisecondsSinceEpoch}';
    _status = AuthStatus.authenticated;

    // Save to local storage
    await _authService.saveLocalUser(_user!);

    notifyListeners();
  }

  Future<bool> bypassRegisterStudent(Map<String, dynamic> data) async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();

    try {
      // Create user from registration data
      _user = UserModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: data['fullName'] ?? data['name'] ?? 'Student',
        email: data['email'] ?? '',
        role: 'student',
        phone: data['phone'] ?? '',
        address: data['address'],
        subjects: data['subjects'] != null ? List<String>.from(data['subjects']) : [],
        grade: data['class'] ?? data['grade'],
        location: data['location'],
      );

      _token = 'bypass_token_${DateTime.now().millisecondsSinceEpoch}';
      _status = AuthStatus.authenticated;

      // Save to local storage
      await _authService.saveLocalUser(_user!);

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<bool> bypassRegisterTutor(Map<String, dynamic> data) async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();

    try {
      // Create user from registration data
      _user = UserModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: data['fullName'] ?? data['name'] ?? 'Tutor',
        email: data['email'] ?? '',
        role: 'tutor',
        phone: data['phone'] ?? '',
        address: data['address'],
        subjects: data['subjects'] != null ? List<String>.from(data['subjects']) : [],
        qualification: data['qualification'],
        experience: data['class'] ?? data['experience'],
        hourlyRate: data['hourlyRate'],
        bio: data['bio'],
        location: data['location'],
      );

      _token = 'bypass_token_${DateTime.now().millisecondsSinceEpoch}';
      _status = AuthStatus.authenticated;

      // Save to local storage
      await _authService.saveLocalUser(_user!);

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }
}