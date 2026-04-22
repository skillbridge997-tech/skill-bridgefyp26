class EnrollmentModel {
  final String? id;
  final String student;
  final dynamic course; // Can be String (courseId) or CourseModel object
  final String? createdAt;
  final String? updatedAt;

  EnrollmentModel({
    this.id,
    required this.student,
    required this.course,
    this.createdAt,
    this.updatedAt,
  });

  // Factory constructor to create an EnrollmentModel from JSON
  factory EnrollmentModel.fromJson(Map<String, dynamic> json) {
    return EnrollmentModel(
      id: json['_id'] as String? ?? json['id'] as String?,
      student: json['student'] as String? ?? '',
      course: json['course'], // Can be String or Map
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );
  }

  // Method to convert EnrollmentModel to JSON
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'student': student,
      'course': course,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  // Get course ID whether course is String or Map
  String? get courseId {
    if (course is String) {
      return course as String;
    } else if (course is Map) {
      return (course as Map)['_id'] as String?;
    }
    return null;
  }

  @override
  String toString() {
    return 'EnrollmentModel(id: $id, student: $student, course: $courseId)';
  }
}

