import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:student_tutor_app/models/user_model.dart';
import 'package:student_tutor_app/services/api_service.dart';

class AuthService {
  final ApiService _apiService;
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';

  AuthService(this._apiService);

  // Login - accepts either email or phone number
  Future<Map<String, dynamic>> login(String emailOrPhone, String password) async {
    try {
      final response = await _apiService.post('api/auth/login', {
        'emailOrPhone': emailOrPhone,
        'password': password,
      });

      print('📥 Login Response: $response');

      // Handle response format: {success, message, data: {token, userId, ...}}
      Map<String, dynamic> userData = {};
      String? token;

      final rawData = response['data'];
      print('📦 Login rawData runtimeType: ${rawData.runtimeType}');

      if (rawData != null) {
        if (rawData is Map) {
          final data = Map<String, dynamic>.from(rawData);
          token = (data['token'] is String) ? data['token'] as String : null;
          // Prepare user data by removing token
          userData = Map<String, dynamic>.from(data);
          userData.remove('token');
        } else if (rawData is List) {
          if (rawData.isEmpty) {
            print('❌ Login data is an empty list');
            throw Exception('Login returned empty data list');
          }
          if (rawData[0] is Map) {
            final data = Map<String, dynamic>.from(rawData[0]);
            token = (data['token'] is String) ? data['token'] as String : null;
            userData = Map<String, dynamic>.from(data);
            userData.remove('token');
          } else {
            print('❌ Unexpected element type inside data list: ${rawData[0].runtimeType}');
            throw Exception('Unexpected data element type in login response');
          }
        } else {
          print('❌ Unexpected rawData type: ${rawData.runtimeType}');
          throw Exception('Unexpected data type from server: ${rawData.runtimeType}');
        }
      } else if (response['token'] != null) {
        token = response['token'] as String?;
        if (response['user'] != null && response['user'] is Map) {
          userData = Map<String, dynamic>.from(response['user']);
        }
      }

      if (token == null || token.isEmpty) {
        print('❌ Token not found in login response. Response keys: ${response.keys}');
        throw Exception('No token received from server');
      }

      // Normalize user data: map userId to id if present
      if (userData['userId'] != null) {
        userData['id'] = userData['userId'];
      }

      print('📦 User data prepared for model: ${userData.keys}');

      final user = UserModel.fromJson(userData);

      // Save token and user data
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      await prefs.setString(_userKey, user.toJsonString());

      print('✅ Login successful. Token and user data saved.');
      print('✅ User: ${user.name} (${user.role})');

      return {'token': token, 'user': user};
    } catch (e) {
      print('❌ Login error: $e');
      // Re-throw the error to be handled by AuthProvider
      rethrow;
    }
  }

  // Register Student
  Future<Map<String, dynamic>> registerStudent(Map<String, dynamic> data) async {
    try {
      final response = await _apiService.post('api/auth/register', data);

      print('📥 Registration Response: $response');

      // Backend now returns: {success, message, email} (NO TOKEN)
      if (response['success'] != true) {
        throw Exception(response['message'] ?? 'Registration failed');
      }

      // Return email for OTP verification
      return {
        'success': true,
        'email': response['email'] ?? data['email'],
        'message': response['message'] ?? 'OTP sent to your email',
      };
    } catch (e) {
      print('❌ Registration error: $e');
      rethrow;
    }
  }

  // Register Tutor
  Future<Map<String, dynamic>> registerTutor(Map<String, dynamic> data) async {
    try {
      final response = await _apiService.post('api/auth/register', data);

      print('📥 Registration Response: $response');

      // Backend now returns: {success, message, email} (NO TOKEN)
      if (response['success'] != true) {
        throw Exception(response['message'] ?? 'Registration failed');
      }

      // Return email for OTP verification
      return {
        'success': true,
        'email': response['email'] ?? data['email'],
        'message': response['message'] ?? 'OTP sent to your email',
      };
    } catch (e) {
      print('❌ Registration error: $e');
      rethrow;
    }
  }

  // Verify OTP
  Future<Map<String, dynamic>> verifyOtp(Map<String, dynamic> data) async {
    try {
      final response = await _apiService.post('api/auth/verify-otp', data);

      print('📥 OTP Verification Response: $response');

      if (response['success'] != true || response['data'] == null) {
        print('❌ verifyOtp: server returned failure or no data: ${response['message']}');
        throw Exception(response['message'] ?? 'OTP verification failed');
      }

      final rawData = response['data'];
      Map<String, dynamic> responseData;

      if (rawData is List) {
        if (rawData.isEmpty) throw Exception('OTP verification returned empty data list');
        // Prefer first Map element if present
        if (rawData[0] is Map) {
          responseData = Map<String, dynamic>.from(rawData[0]);
        } else {
          throw Exception('Unexpected data element type: ${rawData[0].runtimeType}');
        }
      } else if (rawData is Map) {
        responseData = Map<String, dynamic>.from(rawData);
      } else {
        throw Exception('Unexpected data type from server: ${rawData.runtimeType}');
      }

      // Recursive normalization function
      dynamic normalize(dynamic v) {
        if (v == null) return null;
        if (v is List) {
          if (v.isEmpty) return null;
          // If list contains a single element, collapse it
          if (v.length == 1) return normalize(v[0]);
          // If list contains maps, normalize each map
          if (v.every((e) => e is Map)) {
            return v.map((e) => normalize(Map<String, dynamic>.from(e as Map))).toList();
          }
          // Otherwise join primitives into a comma-separated string
          return v.map((e) => e?.toString() ?? '').where((s) => s.isNotEmpty).join(', ');
        }
        if (v is Map) {
          final m = Map<String, dynamic>.from(v);
          for (final key in List<String>.from(m.keys)) {
            m[key] = normalize(m[key]);
          }
          return m;
        }
        return v;
      }

      // Normalize responseData recursively
      final normalized = normalize(responseData);
      if (normalized is Map<String, dynamic>) {
        responseData = normalized;
      } else {
        throw Exception('Normalized responseData is not a Map, found: ${normalized.runtimeType}');
      }

      final token = responseData['token'] is String ? responseData['token'] as String : null;
      if (token == null || token.isEmpty) {
        print('❌ verifyOtp: token missing in responseData keys: ${responseData.keys}');
        throw Exception('Token not received from server');
      }

      // Prepare user data
      final userData = Map<String, dynamic>.from(responseData);
      userData.remove('token'); // Remove token from user data

      // If any top-level field is a List with a Map as first element, collapse it to that Map
      final keys = List<String>.from(userData.keys);
      for (final k in keys) {
        final v = userData[k];
        if (v is List && v.isNotEmpty && v[0] is Map) {
          userData[k] = Map<String, dynamic>.from(v[0]);
          print('ℹ️ verifyOtp: collapsed list field "$k" to Map');
        }
      }

      // Merge common nested keys into top-level if they exist
      const nestedKeys = ['user', 'pegonUserDetail', 'teacher', 'profile', 'data'];
      for (final nk in nestedKeys) {
        if (userData[nk] != null && userData[nk] is Map) {
          final nested = Map<String, dynamic>.from(userData[nk]);
          userData.addAll(nested);
          print('ℹ️ verifyOtp: merged nested key "$nk" into top-level');
        }
      }

      // Map userId to id for UserModel
      if (userData['userId'] != null) {
        userData['id'] = userData['userId'];
      }

      // Log final userData shape and JSON for debugging
      try {
        print('📦 verifyOtp: final userData keys: ${userData.keys}');
        print('📦 verifyOtp: final userData json: ${jsonEncode(userData)}');
      } catch (_) {
        print('📦 verifyOtp: final userData keys: ${userData.keys} (failed to jsonEncode)');
      }

      // Build UserModel defensively and surface clear errors
      late UserModel user;
      try {
        user = UserModel.fromJson(userData);
      } catch (err, st) {
        print('❌ UserModel.fromJson failed. Payload: ${userData}');
        print('❌ Exception: $err');
        print('❌ Stack: $st');
        // Construct a fallback UserModel using available fields to avoid crashing the app
        try {
          user = UserModel(
            id: (userData['id'] ?? userData['_id'] ?? DateTime.now().millisecondsSinceEpoch.toString()).toString(),
            email: (userData['email'] ?? '') as String? ?? '',
            name: (userData['name'] ?? userData['fullName'] ?? 'User').toString(),
            role: (userData['role'] ?? userData['category'] ?? 'student').toString(),
            phone: userData['phone']?.toString(),
            profilePicUrl: userData['profilePicUrl']?.toString() ?? userData['image']?.toString(),
            address: userData['address']?.toString(),
            location: userData['location'] is Map ? Map<String, dynamic>.from(userData['location']) : null,
            grade: userData['grade']?.toString() ?? (userData['classes'] is List && (userData['classes'] as List).isNotEmpty ? (userData['classes'] as List).first.toString() : null),
            subjects: userData['subjects'] is List ? (userData['subjects'] as List).map((e) => e.toString()).toList() : null,
            qualification: userData['qualification']?.toString(),
            experience: userData['experience']?.toString() ?? userData['experienceYears']?.toString(),
            hourlyRate: userData['hourlyFee']?.toString() ?? userData['hourlyRate']?.toString(),
            bio: userData['bio']?.toString() ?? userData['about']?.toString(),
            board: userData['board']?.toString(),
            classes: userData['classes'] is List ? (userData['classes'] as List).map((e) => e.toString()).toList() : null,
            mode: userData['mode']?.toString(),
            cityArea: userData['cityArea']?.toString(),
            avgRating: userData['avgRating'] is num ? (userData['avgRating'] as num).toDouble() : (userData['rating'] is num ? (userData['rating'] as num).toDouble() : null),
            totalRatings: userData['totalRatings'] is int ? userData['totalRatings'] as int : (userData['totalRatings'] != null ? int.tryParse(userData['totalRatings'].toString()) : null),
          );
          print('⚠️ verifyOtp: used fallback UserModel from partial payload');
        } catch (fallbackErr, fallbackSt) {
          print('❌ Fallback UserModel construction failed: $fallbackErr');
          print(fallbackSt);
          rethrow; // give up if even fallback fails
        }
      }

      // Save to secure storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      await prefs.setString(_userKey, user.toJsonString());

      print('✅ OTP verification successful. User: ${user.name}, Token saved');

      return {'token': token, 'user': user};
    } catch (e) {
      print('❌ OTP verification error: $e');
      rethrow;
    }
  }

  // Resend OTP
  Future<Map<String, dynamic>> resendOtp(String email) async {
    try {
      final response = await _apiService.post('api/auth/resend-otp', {
        'email': email,
      });

      print('📥 Resend OTP Response: $response');

      if (response['success'] != true) {
        throw Exception(response['message'] ?? 'Failed to resend OTP');
      }

      return {
        'success': true,
        'email': response['data']?['email'] ?? email,
        'message': response['message'] ?? 'OTP resent successfully',
        'expiresIn': response['data']?['expiresIn'] ?? '10 minutes',
      };
    } catch (e) {
      print('❌ Resend OTP error: $e');
      rethrow;
    }
  }

  // Logout
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    // You might also want to call an API endpoint to invalidate the token on the server
    // await _apiService.post('auth/logout', {}, token: currentToken);
  }

  // Check for saved token (for auto-login)
  Future<Map<String, dynamic>?> tryAutoLogin() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      print('🔍 Checking for saved auth data...');

      if (!prefs.containsKey(_tokenKey)) {
        print('❌ No token found in storage');
        return null;
      }

      final token = prefs.getString(_tokenKey);
      print('✅ Token found: ${token?.substring(0, 20)}...');

      final userDataString = prefs.getString(_userKey);
      if (userDataString == null || userDataString.isEmpty) {
        print('❌ No user data found in storage');
        // Data is inconsistent, log out
        await logout();
        return null;
      }

      print('✅ User data found in storage');
      print('✅ Auto-login successful');

      // Return token so AuthProvider can load user
      return {'token': token};
    } catch (e) {
      print('❌ Error during auto-login: $e');
      return null;
    }
  }

  // Fetch User Profile / Refresh current user data
  // GET /api/auth/me - Requires Bearer token
  Future<UserModel> fetchUserProfile(String token) async {
    try {
      final response = await _apiService.get('api/auth/me', token: token);

      print('📥 Fetch User Profile Response: $response');

      if (response['success'] != true || response['data'] == null) {
        throw Exception(response['message'] ?? 'Failed to fetch user profile');
      }

      final userData = response['data'];
      final user = UserModel.fromJson(userData);

      // Update local storage with refreshed data
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, user.toJsonString());

      return user;
    } catch(e) {
      print('❌ Fetch user profile error: $e');
      rethrow;
    }
  }

  // Refresh current user data (for pull-to-refresh)
  Future<UserModel?> refreshCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);
      if (token == null) {
        print('❌ No token found for refresh');
        return null;
      }
      return await fetchUserProfile(token);
    } catch (e) {
      print('❌ Refresh current user error: $e');
      return null;
    }
  }

  // Local storage methods for bypass mode
  Future<void> saveLocalUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, user.toJsonString());
    await prefs.setString(_tokenKey, 'bypass_token');
  }

  Future<UserModel?> getLocalUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userDataString = prefs.getString(_userKey);
      if (userDataString == null) {
        return null;
      }
      return UserModel.fromJsonString(userDataString);
    } catch (e) {
      return null;
    }
  }
}