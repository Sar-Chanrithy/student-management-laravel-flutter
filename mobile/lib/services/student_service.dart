import '../models/student.dart';
import 'api_service.dart';

class StudentService {
  final ApiService _api;

  StudentService({ApiService? apiService}) : _api = apiService ?? ApiService();

  Future<List<Student>> getStudents({String? search}) async {
    final query = (search != null && search.trim().isNotEmpty)
        ? {'search': search.trim()}
        : null;
    final response = await _api.get('/students', queryParams: query);
    final list = (response['data'] as List<dynamic>? ?? []);
    return list
        .map((item) => Student.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Student> getStudentById(int id) async {
    final response = await _api.get('/students/$id');
    return Student.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<Student> createStudent({
    required String name,
    required String gender,
    required String email,
    required String phone,
    required String address,
  }) async {
    final response = await _api.post('/students', {
      'name': name.trim(),
      'gender': gender,
      'email': email.trim(),
      'phone': phone.trim(),
      'address': address.trim(),
    });
    return Student.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<Student> updateStudent({
    required int id,
    required String name,
    required String gender,
    required String email,
    required String phone,
    required String address,
  }) async {
    final response = await _api.put('/students/$id', {
      'name': name.trim(),
      'gender': gender,
      'email': email.trim(),
      'phone': phone.trim(),
      'address': address.trim(),
    });
    return Student.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<void> deleteStudent(int id) async {
    await _api.delete('/students/$id');
  }
}
