class RatingModel {
  final String? id;
  final String teacher;
  final String student;
  final int rating;
  final String? comment;
  final String? studentName;
  final String? studentImage;
  final String? createdAt;
  final String? updatedAt;

  RatingModel({
    this.id,
    required this.teacher,
    required this.student,
    required this.rating,
    this.comment,
    this.studentName,
    this.studentImage,
    this.createdAt,
    this.updatedAt,
  });

  factory RatingModel.fromJson(Map<String, dynamic> json) {
    // Handle student field - can be string ID or object
    String studentId = '';
    String? studentName;
    String? studentImage;

    if (json['student'] is Map) {
      final studentData = json['student'] as Map<String, dynamic>;
      studentId = (studentData['_id'] ?? studentData['id'] ?? '').toString();
      studentName = studentData['fullName'] ?? studentData['name'];
      studentImage = studentData['image'] ?? studentData['profilePicUrl'];
    } else {
      studentId = (json['student'] ?? '').toString();
    }

    return RatingModel(
      id: (json['_id'] ?? json['id'])?.toString(),
      teacher: (json['teacher'] ?? '').toString(),
      student: studentId,
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      comment: json['comment'] as String?,
      studentName: studentName ?? json['studentName'] as String?,
      studentImage: studentImage ?? json['studentImage'] as String?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'teacherId': teacher,
      'rating': rating,
      'comment': comment,
    };
  }

  /// Get formatted date string
  String get formattedDate {
    if (createdAt == null) return '';
    try {
      final date = DateTime.parse(createdAt!);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays == 0) {
        if (difference.inHours == 0) {
          return '${difference.inMinutes} min ago';
        }
        return '${difference.inHours} hours ago';
      } else if (difference.inDays == 1) {
        return 'Yesterday';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} days ago';
      } else if (difference.inDays < 30) {
        return '${(difference.inDays / 7).floor()} weeks ago';
      } else {
        return '${date.day}/${date.month}/${date.year}';
      }
    } catch (e) {
      return createdAt ?? '';
    }
  }

  @override
  String toString() {
    return 'RatingModel(id: $id, teacher: $teacher, student: $student, rating: $rating)';
  }
}

