class Course {
  final int id;
  final String courseName;
  final String description;
  final int? enrollmentsCount;
  final String? createdAt;
  final String? updatedAt;

  const Course({
    required this.id,
    required this.courseName,
    required this.description,
    this.enrollmentsCount,
    this.createdAt,
    this.updatedAt,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: (json['id'] as num).toInt(),
      courseName: (json['course_name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      enrollmentsCount: json['enrollments_count'] is num
          ? (json['enrollments_count'] as num).toInt()
          : null,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'course_name': courseName,
      'description': description,
    };
  }
}
