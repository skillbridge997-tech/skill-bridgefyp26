import 'dart:convert';

class UserModel {
  final String id;
  final String email;
  final String name;
  final String role; // 'student' or 'tutor'
  final String? phone;
  final String? profilePicUrl;
  final String? address; // Used for location detail
  final Map<String, dynamic>? location; // For lat/lng data

  // Student-specific fields
  final String? grade; // e.g., '9', '10', 'O-Levels'

  // Tutor-specific fields (now used in TutorProfileScreen)
  final List<String>? subjects;
  final String? qualification;
  final String? experience;
  final String? hourlyRate;
  final String? bio;

  // Additional tutor fields from API
  final String? board;
  final List<String>? classes;
  final String? mode;
  final String? cityArea;
  final double? avgRating;
  final int? totalRatings;

  // Parent-specific fields
  final List<UserModel>? children;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.phone,
    this.profilePicUrl,
    this.address,
    this.location,
    this.grade,
    this.subjects,
    this.qualification,
    this.experience,
    this.hourlyRate,
    this.bio,
    this.board,
    this.classes,
    this.mode,
    this.cityArea,
    this.avgRating,
    this.totalRatings,
    this.children,
  });

  // Factory constructor for creating a UserModel from a Map (like from Firestore/API)
  factory UserModel.fromJson(Map<String, dynamic> json) {
    print('📦 Parsing user from JSON: ${json.keys}');
    print('📦 Raw JSON data: $json');

    // Helper to safely parse list of strings
    List<String>? parseStringList(dynamic value) {
      if (value == null) return null;
      if (value is List) {
        return value.map((e) => e.toString()).toList();
      }
      return null;
    }

    // Helper to safely parse double
    double? parseDouble(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value);
      return null;
    }

    // Helper to safely parse int
    int? parseInt(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value);
      return null;
    }

    return UserModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      email: json['email']?.toString() ?? '',
      // Handle both 'name' and 'fullName' from backend
      name: (json['name'] ?? json['fullName'] ?? 'User').toString(),
      // Handle both 'role' and 'category' from backend
      role: (json['role'] ?? json['category'] ?? 'student').toString(),
      phone: json['phone']?.toString(),
      profilePicUrl: json['profilePicUrl']?.toString() ?? json['image']?.toString(),
      address: json['address']?.toString(),
      location: json['location'] as Map<String, dynamic>?,
      grade: json['grade']?.toString() ?? (json['classes'] != null && json['classes'] is List && (json['classes'] as List).isNotEmpty ? (json['classes'] as List).first.toString() : null),
      // Handle subjects as List<dynamic> and cast to List<String>
      subjects: parseStringList(json['subjects']),
      qualification: json['qualification']?.toString(),
      experience: json['experience']?.toString() ?? json['experienceYears']?.toString(),
      hourlyRate: json['hourlyRate']?.toString() ?? json['hourlyFee']?.toString() ?? json['perHourRate']?.toString(),
      bio: json['bio']?.toString() ?? json['about']?.toString(),
      // Additional tutor fields
      board: json['board']?.toString(),
      classes: parseStringList(json['classes']),
      mode: json['mode']?.toString(),
      cityArea: json['cityArea']?.toString(),
      avgRating: parseDouble(json['avgRating']) ?? parseDouble(json['rating']),
      totalRatings: parseInt(json['totalRatings']),
      children: json['children'] != null && json['children'] is List
          ? (json['children'] as List).map((i) => UserModel.fromJson(i as Map<String, dynamic>)).toList()
          : null,
    );
  }

  // Method for converting a UserModel to a Map (for sending to Firestore/API)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'role': role,
      'phone': phone,
      'profilePicUrl': profilePicUrl,
      'address': address,
      'location': location,
      'grade': grade,
      'subjects': subjects,
      'qualification': qualification,
      'experience': experience,
      'hourlyRate': hourlyRate,
      'bio': bio,
      'board': board,
      'classes': classes,
      'mode': mode,
      'cityArea': cityArea,
      'avgRating': avgRating,
      'totalRatings': totalRatings,
      'children': children?.map((c) => c.toJson()).toList(),
    };
  }

  // Utility method to easily create a new instance with updated properties (used in HomeTab)
  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    String? role,
    String? phone,
    String? profilePicUrl,
    String? address,
    List<String>? subjects,
    String? grade,
    String? qualification,
    String? experience,
    String? hourlyRate,
    String? bio,
    Map<String, dynamic>? location,
    String? board,
    List<String>? classes,
    String? mode,
    String? cityArea,
    double? avgRating,
    int? totalRatings,
    List<UserModel>? children,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      profilePicUrl: profilePicUrl ?? this.profilePicUrl,
      address: address ?? this.address,
      subjects: subjects ?? this.subjects,
      grade: grade ?? this.grade,
      qualification: qualification ?? this.qualification,
      experience: experience ?? this.experience,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      bio: bio ?? this.bio,
      location: location ?? this.location,
      board: board ?? this.board,
      classes: classes ?? this.classes,
      mode: mode ?? this.mode,
      cityArea: cityArea ?? this.cityArea,
      avgRating: avgRating ?? this.avgRating,
      totalRatings: totalRatings ?? this.totalRatings,
      children: children ?? this.children,
    );
  }

  // Helper methods for JSON string conversion (for SharedPreferences)
  String toJsonString() {
    return json.encode(toJson());
  }

  static UserModel fromJsonString(String jsonString) {
    try {
      final map = json.decode(jsonString) as Map<String, dynamic>;
      return UserModel.fromJson(map);
    } catch (e) {
      print('❌ Error parsing user from JSON string: $e');
      rethrow;
    }
  }

  static Map<String, dynamic> _parseMapFromString(String str) {
    // Deprecated - use json.decode instead
    final map = <String, dynamic>{};
    
    // Remove outer braces and split by comma (this is a simplified approach)
    final cleanStr = str.replaceAll('{', '').replaceAll('}', '');
    final pairs = cleanStr.split(', ');
    
    for (final pair in pairs) {
      final keyValue = pair.split(': ');
      if (keyValue.length == 2) {
        final key = keyValue[0].trim();
        var value = keyValue[1].trim();
        
        // Handle null values
        if (value == 'null') {
          map[key] = null;
        } else if (value.startsWith('[') && value.endsWith(']')) {
          // Handle lists (simplified)
          final listStr = value.substring(1, value.length - 1);
          if (listStr.isEmpty) {
            map[key] = [];
          } else {
            map[key] = listStr.split(', ').map((e) => e.trim()).toList();
          }
        } else {
          map[key] = value;
        }
      }
    }
    
    return map;
  }
}