import 'package:flutter/material.dart';

import '../models/course.dart';
import '../models/enrollment.dart';
import '../models/student.dart';
import '../services/course_service.dart';
import '../services/enrollment_service.dart';
import '../services/student_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/enrollment_card.dart';
import '../widgets/loading_view.dart';

class EnrollmentScreen extends StatefulWidget {
  final int refreshToken;
  final VoidCallback onDataChanged;

  const EnrollmentScreen({
    super.key,
    required this.refreshToken,
    required this.onDataChanged,
  });

  @override
  State<EnrollmentScreen> createState() => _EnrollmentScreenState();
}

class _EnrollmentScreenState extends State<EnrollmentScreen> {
  final _studentService = StudentService();
  final _courseService = CourseService();
  final _enrollmentService = EnrollmentService();

  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  List<Student> _students = [];
  List<Course> _courses = [];
  List<Enrollment> _enrollments = [];

  int? _selectedStudentId;
  int? _selectedCourseId;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void didUpdateWidget(covariant EnrollmentScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken) {
      _loadData();
    }
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        _studentService.getStudents(),
        _courseService.getCourses(),
        _enrollmentService.getEnrollments(),
      ]);

      if (!mounted) return;
      final students = results[0] as List<Student>;
      final courses = results[1] as List<Course>;
      final enrollments = results[2] as List<Enrollment>;

      setState(() {
        _students = students;
        _courses = courses;
        _enrollments = enrollments;

        if (_selectedStudentId != null &&
            !students.any((s) => s.id == _selectedStudentId)) {
          _selectedStudentId = null;
        }
        if (_selectedCourseId != null &&
            !courses.any((c) => c.id == _selectedCourseId)) {
          _selectedCourseId = null;
        }
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submitEnrollment() async {
    if (_selectedStudentId == null || _selectedCourseId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select both a student and a course.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await _enrollmentService.createEnrollment(
        studentId: _selectedStudentId!,
        courseId: _selectedCourseId!,
        enrollmentDate: _formatDate(_selectedDate),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enrollment submitted successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      widget.onDataChanged();
      await _loadData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _deleteEnrollment(Enrollment enrollment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Enrollment'),
        content: const Text(
          'Are you sure you want to remove this enrollment record?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _enrollmentService.deleteEnrollment(enrollment.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enrollment removed successfully.'),
          backgroundColor: Colors.green,
        ),
      );
      widget.onDataChanged();
      await _loadData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enrollments'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loadData,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return const LoadingView(message: 'Loading enrollment data...');
    }

    if (_errorMessage != null) {
      return EmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'Could Not Load Enrollments',
        subtitle: _errorMessage!,
        actionLabel: 'Retry',
        onAction: _loadData,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Enrollment Form Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Enroll Student in Course',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<int>(
                    initialValue: _selectedStudentId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Select Student',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    items: _students
                        .map(
                          (s) => DropdownMenuItem<int>(
                            value: s.id,
                            child: Text(
                              '${s.name} (${s.email})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _selectedStudentId = value),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: _selectedCourseId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Select Course',
                      prefixIcon: Icon(Icons.menu_book_outlined),
                    ),
                    items: _courses
                        .map(
                          (c) => DropdownMenuItem<int>(
                            value: c.id,
                            child: Text(
                              c.courseName,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _selectedCourseId = value),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Enrollment Date',
                        prefixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatDate(_selectedDate),
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const Icon(Icons.edit_calendar_outlined, size: 20),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _isSubmitting ? null : _submitEnrollment,
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.assignment_turned_in_rounded),
                    label: Text(
                      _isSubmitting ? 'Submitting...' : 'Submit Enrollment',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),

          // Active Enrollments List
          Text(
            'Current Enrollments (${_enrollments.length})',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 10),
          if (_enrollments.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('No enrollments yet. Use the form above to add one.'),
              ),
            )
          else
            ..._enrollments.map(
              (enrollment) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: EnrollmentCard(
                  enrollment: enrollment,
                  onDelete: () => _deleteEnrollment(enrollment),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
