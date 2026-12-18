import 'course.dart';
import 'student.dart';

class Enrollment {
  final int id;
  final int studentId;
  final int courseId;
  final String enrollmentDate;
  final Student? student;
  final Course? course;

  const Enrollment({
    required this.id,
    required this.studentId,
    required this.courseId,
    required this.enrollmentDate,
    this.student,
    this.course,
  });

  factory Enrollment.fromJson(Map<String, dynamic> json) {
    return Enrollment(
      id: (json['id'] as num).toInt(),
      studentId: (json['student_id'] as num).toInt(),
      courseId: (json['course_id'] as num).toInt(),
      enrollmentDate: (json['enrollment_date'] ?? '').toString(),
      student: json['student'] is Map<String, dynamic>
          ? Student.fromJson(json['student'] as Map<String, dynamic>)
          : null,
      course: json['course'] is Map<String, dynamic>
          ? Course.fromJson(json['course'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'student_id': studentId,
      'course_id': courseId,
      'enrollment_date': enrollmentDate,
    };
  }
}
