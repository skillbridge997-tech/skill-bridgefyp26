class StudentSummary {
  final String? studentId;
  final String? fullName;
  final String? email;
  final String? profilePicUrl;

  StudentSummary({this.studentId, this.fullName, this.email, this.profilePicUrl});

  factory StudentSummary.fromJson(Map<dynamic, dynamic> json) {
    return StudentSummary(
      studentId: (json['studentId'] ?? json['_id'] ?? json['id'])?.toString(),
      fullName: (json['fullName'] ?? json['name'])?.toString(),
      email: json['email'] as String?,
      profilePicUrl: (json['image'] ?? json['profilePicUrl']) as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'studentId': studentId,
      'fullName': fullName,
      'email': email,
      'image': profilePicUrl,
    };
  }
}

class CourseModel {
  final String? id;
  final String title;
  final String description;
  final String subject;
  final String classLevel;
  final String startDate;
  final String endDate;
  final String classDays;
  final String startTime;
  final String endTime;
  final double hourlyFee;
  final int totalCreditHours;
  final dynamic teacher; // Can be String (teacherId) or Map (teacher object)
  final int? studentCount;
  final String? createdAt;
  final String? updatedAt;
  final String? demoVideoUrl;
  final List<StudentSummary>? students; // Added: list of enrolled students

  CourseModel({
    this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.classLevel,
    required this.startDate,
    required this.endDate,
    required this.classDays,
    required this.startTime,
    required this.endTime,
    required this.hourlyFee,
    required this.totalCreditHours,
    this.teacher,
    this.studentCount,
    this.createdAt,
    this.updatedAt,
    this.demoVideoUrl,
    this.students,
  });

  // Factory constructor to create a CourseModel from JSON
  factory CourseModel.fromJson(Map<String, dynamic> json) {
    // Handle classDays as either array or string
    String classDaysStr = '';
    if (json['classDays'] != null) {
      if (json['classDays'] is List) {
        classDaysStr = (json['classDays'] as List).join(', ');
      } else if (json['classDays'] is String) {
        classDaysStr = json['classDays'] as String;
      }
    }

    // Parse students defensively
    List<StudentSummary>? studentsList;
    final rawStudents = json['students'] ?? json['studentsList'] ?? json['studentsData'];
    if (rawStudents != null) {
      if (rawStudents is List) {
        studentsList = rawStudents
            .where((e) => e != null)
            .map((e) {
              if (e is Map) return StudentSummary.fromJson(e);
              // If element is a string id, wrap minimal object
              if (e is String) return StudentSummary(studentId: e);
              return null;
            })
            .whereType<StudentSummary>()
            .toList();
      } else if (rawStudents is Map) {
        studentsList = [StudentSummary.fromJson(Map<dynamic, dynamic>.from(rawStudents))];
      }
    }

    return CourseModel(
      id: json['_id'] as String? ?? json['id'] as String?,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      classLevel: json['classLevel'] as String? ?? '',
      startDate: json['startDate'] as String? ?? '',
      endDate: json['endDate'] as String? ?? '',
      classDays: classDaysStr,
      startTime: json['startTime'] as String? ?? '',
      endTime: json['endTime'] as String? ?? '',
      hourlyFee: (json['hourlyFee'] as num?)?.toDouble() ?? 0.0,
      totalCreditHours: json['totalCreditHours'] as int? ?? 0,
      teacher: json['teacher'], // Can be String or Map
      studentCount: json['studentCount'] as int?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
      demoVideoUrl: json['demoVideoUrl'] as String?,
      students: studentsList,
    );
  }

  // Get teacher name from teacher object
  String? get teacherName {
    if (teacher is Map) {
      return (teacher as Map)['fullName'] as String?;
    }
    return null;
  }

  // Get teacher rating from teacher object
  double? get teacherRating {
    if (teacher is Map) {
      return ((teacher as Map)['avgRating'] as num?)?.toDouble();
    }
    return null;
  }

  // Get teacher ID from teacher object or string
  String? get teacherId {
    if (teacher is String) {
      return teacher as String;
    } else if (teacher is Map) {
      return (teacher as Map)['_id'] as String?;
    }
    return null;
  }

  // Method to convert CourseModel to JSON
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'description': description,
      'subject': subject,
      'classLevel': classLevel,
      'startDate': startDate,
      'endDate': endDate,
      'classDays': classDays,
      'startTime': startTime,
      'endTime': endTime,
      'hourlyFee': hourlyFee,
      'totalCreditHours': totalCreditHours,
      'teacher': teacher,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'demoVideoUrl': demoVideoUrl,
      'students': students?.map((s) => s.toJson()).toList(),
    };
  }

  // Method to convert CourseModel to JSON for API requests (without id, timestamps)
  Map<String, dynamic> toApiJson() {
    // Convert comma-separated string to array for API
    List<String> classDaysArray = classDays.split(',').map((day) => day.trim()).toList();

    return {
      'title': title,
      'description': description,
      'subject': subject,
      'classLevel': classLevel,
      'startDate': startDate,
      'endDate': endDate,
      'classDays': classDaysArray,
      'startTime': startTime,
      'endTime': endTime,
      'hourlyFee': hourlyFee,
      'totalCreditHours': totalCreditHours,
      'demoVideoUrl': demoVideoUrl,
    };
  }

  // CopyWith method for creating modified copies
  CourseModel copyWith({
    String? id,
    String? title,
    String? description,
    int? studentCount,
    String? subject,
    String? classLevel,
    String? startDate,
    String? endDate,
    String? classDays,
    String? startTime,
    String? endTime,
    double? hourlyFee,
    int? totalCreditHours,
    String? teacher,
    String? createdAt,
    String? updatedAt,
    String? demoVideoUrl,
    List<StudentSummary>? students,
  }) {
    return CourseModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      subject: subject ?? this.subject,
      classLevel: classLevel ?? this.classLevel,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      classDays: classDays ?? this.classDays,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      hourlyFee: hourlyFee ?? this.hourlyFee,
      totalCreditHours: totalCreditHours ?? this.totalCreditHours,
      teacher: teacher ?? this.teacher,
      studentCount: studentCount ?? this.studentCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      demoVideoUrl: demoVideoUrl ?? this.demoVideoUrl,
      students: students ?? this.students,
    );
  }

  @override
  String toString() {
    return 'CourseModel(id: $id, title: $title, subject: $subject, classLevel: $classLevel, students: ${students?.length ?? 0})';
  }
}
