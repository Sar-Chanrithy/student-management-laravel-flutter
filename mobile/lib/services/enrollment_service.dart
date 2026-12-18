import '../models/enrollment.dart';
import 'api_service.dart';

class EnrollmentService {
  final ApiService _api;

  EnrollmentService({ApiService? apiService})
      : _api = apiService ?? ApiService();

  Future<List<Enrollment>> getEnrollments() async {
    final response = await _api.get('/enrollments');
    final list = (response['data'] as List<dynamic>? ?? []);
    return list
        .map((item) => Enrollment.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Enrollment> createEnrollment({
    required int studentId,
    required int courseId,
    required String enrollmentDate,
  }) async {
    final response = await _api.post('/enrollments', {
      'student_id': studentId,
      'course_id': courseId,
      'enrollment_date': enrollmentDate,
    });
    return Enrollment.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<void> deleteEnrollment(int id) async {
    await _api.delete('/enrollments/$id');
  }
}
