import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../features/auth/domain/entities/user.dart' as app_user;
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/admin/domain/entities/student.dart';
import '../../features/admin/presentation/pages/admin_dashboard_page.dart';
import '../../features/admin/presentation/pages/student_list_page.dart';
import '../../features/admin/presentation/pages/add_student_page.dart';
import '../../features/admin/presentation/pages/edit_student_page.dart';

// Halaman Placeholder
class TeacherHomePage extends StatelessWidget {
  const TeacherHomePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Teacher Dashboard'),
          actions: [IconButton(icon: const Icon(Icons.logout), onPressed: () => context.read<AuthProvider>().logout())]),
      body: const Center(child: Text('Selamat Datang, Guru')),
    );
  }
}

class StudentHomePage extends StatelessWidget {
  const StudentHomePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Student Dashboard'),
          actions: [IconButton(icon: const Icon(Icons.logout), onPressed: () => context.read<AuthProvider>().logout())]),
      body: const Center(child: Text('Selamat Datang, Siswa')),
    );
  }
}

// Konfigurasi Router
class AppRouter {
  final AuthProvider authProvider;
  AppRouter(this.authProvider);

  late final GoRouter router = GoRouter(
    refreshListenable: authProvider,
    initialLocation: '/',
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboardPage(),
        routes: [
          // PERBAIKAN: Struktur rute sederhana kembali
          GoRoute(
            path: 'manage-students',
            builder: (context, state) => const StudentListPage(),
            routes: [
              GoRoute(
                path: 'add',
                builder: (context, state) => const AddStudentPage(),
              ),
              GoRoute(
                path: 'edit/:studentId',
                builder: (context, state) {
                  final student = state.extra as Student?;
                  if (student != null) {
                    return EditStudentPage(student: student);
                  } else {
                    return const Scaffold(
                      body: Center(
                        child: Text('Error: Data siswa tidak ditemukan.'),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/teacher',
        builder: (context, state) => const TeacherHomePage(),
      ),
      GoRoute(
        path: '/student',
        builder: (context, state) => const StudentHomePage(),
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
