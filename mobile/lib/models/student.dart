import 'enrollment.dart';

class Student {
  final int id;
  final String name;
  final String gender;
  final String email;
  final String phone;
  final String address;
  final int? enrollmentsCount;
  final List<Enrollment> enrollments;
  final String? createdAt;
  final String? updatedAt;

  const Student({
    required this.id,
    required this.name,
    required this.gender,
    required this.email,
    required this.phone,
    required this.address,
    this.enrollmentsCount,
    this.enrollments = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    final rawEnrollments = json['enrollments'];
    final parsedEnrollments = rawEnrollments is List
        ? rawEnrollments
            .map((e) => Enrollment.fromJson(e as Map<String, dynamic>))
            .toList()
        : <Enrollment>[];

    return Student(
      id: (json['id'] as num).toInt(),
      name: (json['name'] ?? '').toString(),
      gender: (json['gender'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      enrollmentsCount: json['enrollments_count'] is num
          ? (json['enrollments_count'] as num).toInt()
          : null,
      enrollments: parsedEnrollments,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'gender': gender,
      'email': email,
      'phone': phone,
      'address': address,
    };
  }
}
