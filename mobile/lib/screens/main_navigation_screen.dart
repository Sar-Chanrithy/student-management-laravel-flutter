import 'package:flutter/material.dart';

import 'course_list_screen.dart';
import 'dashboard_screen.dart';
import 'enrollment_screen.dart';
import 'student_list_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  // Incrementing this counter triggers active tabs to reload fresh API data.
  int _refreshToken = 0;

  void _onSelectTab(int index) {
    setState(() {
      _selectedIndex = index;
      _refreshToken++;
    });
  }

  void _notifyDataChanged() {
    setState(() {
      _refreshToken++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(
        refreshToken: _refreshToken,
        onNavigateTab: _onSelectTab,
        onDataChanged: _notifyDataChanged,
      ),
      StudentListScreen(
        refreshToken: _refreshToken,
        onDataChanged: _notifyDataChanged,
      ),
      CourseListScreen(
        refreshToken: _refreshToken,
        onDataChanged: _notifyDataChanged,
      ),
      EnrollmentScreen(
        refreshToken: _refreshToken,
        onDataChanged: _notifyDataChanged,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onSelectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline_rounded),
            selectedIcon: Icon(Icons.people_rounded),
            label: 'Students',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Courses',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment_turned_in_rounded),
            label: 'Enrollments',
          ),
        ],
      ),
    );
  }
}
