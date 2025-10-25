import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Entitas
import '../../features/admin/domain/entities/student.dart';
import '../../features/admin/domain/entities/teacher.dart';

// Provider
import '../../features/auth/presentation/providers/auth_provider.dart';

// Halaman-halaman
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/admin/presentation/pages/admin_dashboard_page.dart';
import '../../features/admin/presentation/pages/admin_home_page.dart';

// Manajemen Siswa
import '../../features/admin/presentation/pages/student_list_page.dart';
import '../../features/admin/presentation/pages/add_student_page.dart';
import '../../features/admin/presentation/pages/edit_student_page.dart';

// Manajemen Guru
import '../../features/admin/presentation/pages/teacher_list_page.dart';
import '../../features/admin/presentation/pages/add_teacher_page.dart';
import '../../features/admin/presentation/pages/edit_teacher_page.dart';

// Halaman Home Role-based
import '../../features/teacher/presentation/pages/teacher_home_page.dart';
import '../../features/teacher/presentation/pages/teacher_main_page.dart';
import '../../features/teacher/presentation/pages/teacher_student_list_page.dart'; // Impor halaman baru
import '../../features/student/presentation/pages/student_home_page.dart';
import '../../features/student/presentation/pages/student_main_page.dart';

class AppRouter {
  final AuthProvider authProvider;
  final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

  AppRouter(this.authProvider);

  late final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    refreshListenable: authProvider,
    initialLocation: '/',
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (context, state) => const LoginPage(),
      ),
      // Admin Shell Route
      ShellRoute(
        builder: (context, state, child) {
          return AdminHomePage(child: child);
        },
        routes: [
          GoRoute(
            path: '/admin',
            builder: (context, state) => const AdminDashboardPage(),
          ),
          GoRoute(
            path: '/admin/manage-students',
            builder: (context, state) => const StudentListPage(),
            routes: [
              GoRoute(
                path: 'add',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) => const AddStudentPage(),
              ),
              GoRoute(
                path: 'edit/:studentId',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) {
                  final student = state.extra as Student?;
                  if (student != null) {
                    return EditStudentPage(student: student);
                  } else {
                    return const Scaffold(body: Center(child: Text('Error: Data siswa tidak ditemukan.')));
                  }
                },
              ),
            ],
          ),
          GoRoute(
            path: '/admin/manage-teachers',
            builder: (context, state) => const TeacherListPage(),
            routes: [
              GoRoute(
                path: 'add',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) => const AddTeacherPage(),
              ),
              GoRoute(
                path: 'edit/:teacherId',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) {
                  final teacher = state.extra as Teacher?;
                  if (teacher != null) {
                    return EditTeacherPage(teacher: teacher);
                  } else {
                    return const Scaffold(body: Center(child: Text('Error: Data guru tidak ditemukan.')));
                  }
                },
              ),
            ],
          ),
        ],
      ),
      // Teacher Shell Route
      ShellRoute(
        builder: (context, state, child) {
          return TeacherMainPage(child: child);
        },
        routes: [
          GoRoute(
            path: '/teacher',
            builder: (context, state) => const TeacherHomePage(),
          ),
          GoRoute(
            path: '/teacher/students',
            builder: (context, state) => const TeacherStudentListPage(), // Gunakan halaman baru
          ),
        ],
      ),
      // Student Shell Route
      ShellRoute(
        builder: (context, state, child) {
          return StudentMainPage(child: child);
        },
        routes: [
          GoRoute(
            path: '/student',
            builder: (context, state) => const StudentHomePage(),
          ),
        ],
      ),
    ],
    redirect: (context, state) {
      final loggedIn = authProvider.isLoggedIn;
      final location = state.matchedLocation;

      if (!loggedIn && location != '/') return '/';
      if (loggedIn && location == '/') {
        switch (authProvider.user?.role) {
          case 'admin':
            return '/admin';
          case 'teacher':
            return '/teacher';
          case 'student':
            return '/student';
          default:
            return '/student';
        }
      }
      return null;
    },
  );
}
