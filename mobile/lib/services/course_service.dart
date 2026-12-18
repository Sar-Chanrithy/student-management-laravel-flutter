import '../models/course.dart';
import 'api_service.dart';

class CourseService {
  final ApiService _api;

  CourseService({ApiService? apiService}) : _api = apiService ?? ApiService();

  Future<List<Course>> getCourses({String? search}) async {
    final query = (search != null && search.trim().isNotEmpty)
        ? {'search': search.trim()}
        : null;
    final response = await _api.get('/courses', queryParams: query);
    final list = (response['data'] as List<dynamic>? ?? []);
    return list
        .map((item) => Course.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Course> createCourse({
    required String courseName,
    required String description,
  }) async {
    final response = await _api.post('/courses', {
      'course_name': courseName.trim(),
      'description': description.trim(),
    });
    return Course.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<Course> updateCourse({
    required int id,
    required String courseName,
    required String description,
  }) async {
    final response = await _api.put('/courses/$id', {
      'course_name': courseName.trim(),
      'description': description.trim(),
    });
    return Course.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<void> deleteCourse(int id) async {
    await _api.delete('/courses/$id');
  }
}
