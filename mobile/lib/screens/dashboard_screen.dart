import 'package:flutter/material.dart';

import '../models/course.dart';
import '../models/enrollment.dart';
import '../models/student.dart';
import '../services/course_service.dart';
import '../services/enrollment_service.dart';
import '../services/student_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_view.dart';
import '../widgets/stat_card.dart';
import '../widgets/student_card.dart';
import 'add_student_screen.dart';
import 'student_details_screen.dart';

class DashboardScreen extends StatefulWidget {
  final int refreshToken;
  final ValueChanged<int> onNavigateTab;
  final VoidCallback onDataChanged;

  const DashboardScreen({
    super.key,
    required this.refreshToken,
    required this.onNavigateTab,
    required this.onDataChanged,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _studentService = StudentService();
  final _courseService = CourseService();
  final _enrollmentService = EnrollmentService();

  bool _isLoading = true;
  String? _errorMessage;
  List<Student> _students = [];
  List<Course> _courses = [];
  List<Enrollment> _enrollments = [];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  @override
  void didUpdateWidget(covariant DashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken) {
      _loadDashboard();
    }
  }

  Future<void> _loadDashboard() async {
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
      setState(() {
        _students = results[0] as List<Student>;
        _courses = results[1] as List<Course>;
        _enrollments = results[2] as List<Enrollment>;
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

  Future<void> _openAddStudent() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const AddStudentScreen()),
    );
    if (created == true) {
      widget.onDataChanged();
      _loadDashboard();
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
      _loadDashboard();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loadDashboard,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return const LoadingView(message: 'Loading dashboard summary...');
    }

    if (_errorMessage != null) {
      return EmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'Unable to Load Dashboard',
        subtitle: _errorMessage!,
        actionLabel: 'Retry',
        onAction: _loadDashboard,
      );
    }

    final recentStudents = _students.take(5).toList();

    return RefreshIndicator(
      onRefresh: _loadDashboard,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryColor, Color(0xFF5C6BC0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Welcome Back!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Manage students, courses, and enrollments from one place.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 13.5,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.school_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Summary statistics
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth > 600 ? 3 : 2;
              return GridView.count(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: crossAxisCount == 3 ? 1.25 : 1.15,
                children: [
                  StatCard(
                    title: 'Total Students',
                    value: '${_students.length}',
                    icon: Icons.people_rounded,
                    color: AppTheme.primaryColor,
                    onTap: () => widget.onNavigateTab(1),
                  ),
                  StatCard(
                    title: 'Total Courses',
                    value: '${_courses.length}',
                    icon: Icons.menu_book_rounded,
                    color: AppTheme.secondaryColor,
                    onTap: () => widget.onNavigateTab(2),
                  ),
                  StatCard(
                    title: 'Enrollments',
                    value: '${_enrollments.length}',
                    icon: Icons.assignment_turned_in_rounded,
                    color: AppTheme.accentColor,
                    onTap: () => widget.onNavigateTab(3),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 22),

          // Quick Actions
          Text(
            'Quick Actions',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _openAddStudent,
                  icon: const Icon(Icons.person_add_alt_1_rounded, size: 19),
                  label: const Text('Add Student'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => widget.onNavigateTab(3),
                  icon: const Icon(Icons.add_task_rounded, size: 19),
                  label: const Text('Enroll Now'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Recent Students
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Students',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              TextButton(
                onPressed: () => widget.onNavigateTab(1),
                child: const Text('View All'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (recentStudents.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('No students yet. Tap "Add Student" to create one.'),
              ),
            )
          else
            ...recentStudents.map(
              (student) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: StudentCard(
                  student: student,
                  onTap: () => _openStudentDetails(student),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
