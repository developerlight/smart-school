import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'student_home_page.dart';
// import 'student_profile_page.dart'; // Akan dibuat selanjutnya

class StudentMainPage extends StatefulWidget {
  final Widget child;
  const StudentMainPage({super.key, required this.child});

  @override
  State<StudentMainPage> createState() => _StudentMainPageState();
}

class _StudentMainPageState extends State<StudentMainPage> {
  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/student/profile')) {
      return 1;
    }
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/student');
        break;
      case 1:
        // Nanti akan kita arahkan ke halaman profil
        // context.go('/student/profile');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Halaman Profil akan segera hadir!')),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _calculateSelectedIndex(context),
        onTap: (index) => _onItemTapped(index, context),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
