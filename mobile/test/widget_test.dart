import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:student_management_app/models/student.dart';
import 'package:student_management_app/services/api_service.dart';
import 'package:student_management_app/services/student_service.dart';
import 'package:student_management_app/widgets/student_card.dart';

void main() {
  test('StudentService parses student list and handles CRUD via ApiService',
      () async {
    final mockClient = MockClient((request) async {
      if (request.method == 'GET' && request.url.path.endsWith('/students')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Students retrieved successfully.',
            'data': [
              {
                'id': 1,
                'name': 'Sokha Dara',
                'gender': 'Male',
                'email': 'sokha@university.edu',
                'phone': '+855 12 345 678',
                'address': 'Phnom Penh',
              },
            ],
          }),
          200,
        );
      }

      if (request.method == 'POST' && request.url.path.endsWith('/students')) {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Student created successfully.',
            'data': {
              'id': 2,
              ...body,
            },
          }),
          201,
        );
      }

      return http.Response(
        jsonEncode({'success': false, 'message': 'Not found'}),
        404,
      );
    });

    final api = ApiService(
      baseUrl: 'http://10.0.2.2:8000/api',
      client: mockClient,
    );
    final service = StudentService(apiService: api);

    final students = await service.getStudents();
    expect(students, hasLength(1));
    expect(students.first.name, 'Sokha Dara');

    final created = await service.createStudent(
      name: 'Channary Visal',
      gender: 'Female',
      email: 'channary@university.edu',
      phone: '+855 17 890 123',
      address: 'Phnom Penh',
    );
    expect(created.id, 2);
    expect(created.name, 'Channary Visal');
  });

  testWidgets('StudentCard renders student name, email, and phone',
      (tester) async {
    const student = Student(
      id: 1,
      name: 'Sokha Dara',
      gender: 'Male',
      email: 'sokha@university.edu',
      phone: '+855 12 345 678',
      address: 'Phnom Penh',
    );

    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StudentCard(
            student: student,
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Sokha Dara'), findsOneWidget);
    expect(find.text('sokha@university.edu'), findsOneWidget);
    expect(find.text('+855 12 345 678'), findsOneWidget);

    await tester.tap(find.byType(StudentCard));
    expect(tapped, isTrue);
  });
}
