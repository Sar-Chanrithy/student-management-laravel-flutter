import 'package:flutter/material.dart';

import '../models/student.dart';
import '../services/student_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_view.dart';
import '../widgets/student_card.dart';
import 'add_student_screen.dart';
import 'student_details_screen.dart';

class StudentListScreen extends StatefulWidget {
  final int refreshToken;
  final VoidCallback onDataChanged;

  const StudentListScreen({
    super.key,
    required this.refreshToken,
    required this.onDataChanged,
  });

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  final _studentService = StudentService();
  final _searchController = TextEditingController();

  bool _isLoading = true;
  String? _errorMessage;
  List<Student> _allStudents = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  @override
  void didUpdateWidget(covariant StudentListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken) {
      _loadStudents();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadStudents() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final students = await _studentService.getStudents();
      if (!mounted) return;
      setState(() {
        _allStudents = students;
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

  List<Student> get _filteredStudents {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return _allStudents;
    return _allStudents.where((student) {
      return student.name.toLowerCase().contains(query) ||
          student.email.toLowerCase().contains(query) ||
          student.phone.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _openAddStudent() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const AddStudentScreen()),
    );
    if (created == true) {
      widget.onDataChanged();
      _loadStudents();
    }
  }

  Future<void> _openStudentDetails(Student student) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => StudentDetailsScreen(studentId: student.id),
      ),
    );
    if (changed == true) {
      widget.onDataChanged();
      _loadStudents();
    }
  }

  @override
  Widget build(BuildContext context) {
    final students = _filteredStudents;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Students'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loadStudents,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddStudent,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add Student'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search by name, email, or phone...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const LoadingView(message: 'Loading students...')
                : _errorMessage != null
                    ? EmptyState(
                        icon: Icons.cloud_off_rounded,
                        title: 'Could Not Load Students',
                        subtitle: _errorMessage!,
                        actionLabel: 'Retry',
                        onAction: _loadStudents,
                      )
                    : students.isEmpty
                        ? EmptyState(
                            icon: Icons.people_outline_rounded,
                            title: _searchQuery.isEmpty
                                ? 'No Students Found'
                                : 'No Matching Students',
                            subtitle: _searchQuery.isEmpty
                                ? 'Tap the "Add Student" button to register your first student.'
                                : 'Try searching with a different name, email, or phone.',
                          )
                        : RefreshIndicator(
                            onRefresh: _loadStudents,
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                8,
                                16,
                                92,
                              ),
                              itemCount: students.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final student = students[index];
                                return StudentCard(
                                  student: student,
                                  onTap: () => _openStudentDetails(student),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}
