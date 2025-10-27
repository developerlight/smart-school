import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/domain/entities/student.dart';
import '../../features/admin/domain/entities/teacher.dart';
import '../../features/admin/domain/entities/class.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/admin/presentation/pages/admin_dashboard_page.dart';
import '../../features/admin/presentation/pages/admin_home_page.dart';
import '../../features/admin/presentation/pages/student_list_page.dart';
import '../../features/admin/presentation/pages/add_student_page.dart';
import '../../features/admin/presentation/pages/edit_student_page.dart';
import '../../features/admin/presentation/pages/teacher_list_page.dart';
import '../../features/admin/presentation/pages/add_teacher_page.dart';
import '../../features/admin/presentation/pages/edit_teacher_page.dart';
import '../../features/admin/presentation/pages/class_list_page.dart';
import '../../features/admin/presentation/pages/add_class_page.dart';
import '../../features/admin/presentation/pages/edit_class_page.dart';
import '../../features/admin/presentation/pages/class_details_page.dart';
import '../../features/admin/presentation/pages/subject_list_page.dart';
import '../../features/admin/presentation/pages/academic_year_list_page.dart';
import '../../features/admin/presentation/pages/schedule_management_page.dart'; // Impor halaman jadwal
import '../../features/teacher/presentation/pages/teacher_home_page.dart';
import '../../features/teacher/presentation/pages/teacher_main_page.dart';
import '../../features/teacher/presentation/pages/teacher_student_list_page.dart';
import '../../features/student/presentation/pages/student_home_page.dart';
import '../../features/student/presentation/pages/student_main_page.dart';

class AppRouter {
  final AuthProvider authProvider;
  final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

  AppRouter(this.authProvider);

  GoRouter get router => _router;

  late final GoRouter _router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    refreshListenable: authProvider,
    initialLocation: '/', 
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      // ADMIN
      ShellRoute(
        builder: (context, state, child) => AdminHomePage(child: child),
        routes: [
          GoRoute(
              path: '/admin', builder: (context, state) => const AdminDashboardPage()),
          _buildAdminCrudRoute(
            basePath: '/admin/manage-students',
            listView: const StudentListPage(),
            addView: const AddStudentPage(),
            editViewBuilder: (state) {
              final student = state.extra as Student?;
              return student != null
                  ? EditStudentPage(student: student)
                  : const _ErrorPage(message: 'Data siswa tidak ditemukan.');
            },
          ),
          _buildAdminCrudRoute(
            basePath: '/admin/manage-teachers',
            listView: const TeacherListPage(),
            addView: const AddTeacherPage(),
            editViewBuilder: (state) {
              final teacher = state.extra as Teacher?;
              return teacher != null
                  ? EditTeacherPage(teacher: teacher)
                  : const _ErrorPage(message: 'Data guru tidak ditemukan.');
            },
          ),
          GoRoute(
            path: '/admin/manage-classes',
            builder: (context, state) => const ClassListPage(),
            routes: [
              GoRoute(
                path: 'add',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) => const AddClassPage(),
              ),
              GoRoute(
                path: 'edit',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) {
                  final classData = state.extra as Class?;
                  return classData != null
                      ? EditClassPage(currentClass: classData)
                      : const _ErrorPage(message: 'Data kelas tidak ditemukan.');
                },
              ),
              GoRoute(
                path: ':classId', 
                pageBuilder: (context, state) {
                  final classId = state.pathParameters['classId']!;
                  return CupertinoPage(
                    child: ClassDetailsPage(classId: classId),
                    title: 'Detail Kelas',
                  );
                },
              ),
            ],
          ),
          GoRoute(
            path: '/admin/manage-subjects',
            builder: (context, state) => const SubjectListPage(),
          ),
          GoRoute(
            path: '/admin/manage-academic-years',
            builder: (context, state) => const AcademicYearListPage(),
          ),
          // -- RUTE BARU UNTUK MANAJEMEN JADWAL --
          GoRoute(
            path: '/admin/manage-schedules',
            builder: (context, state) => const ScheduleManagementPage(),
          ),
        ],
      ),
      // TEACHER
      ShellRoute(
        builder: (context, state, child) => TeacherMainPage(child: child),
        routes: [
          GoRoute(path: '/teacher', builder: (context, state) => const TeacherHomePage()),
          GoRoute(path: ' /teacher/students', builder: (context, state) => const TeacherStudentListPage()),
        ],
      ),
      // STUDENT
      ShellRoute(
        builder: (context, state, child) => StudentMainPage(child: child),
        routes: [
          GoRoute(path: '/student', builder: (context, state) => const StudentHomePage()),
        ],
      ),
    ],
    redirect: _redirectLogic,
  );

  GoRoute _buildAdminCrudRoute({
    required String basePath,
    required Widget listView,
    required Widget addView,
    required Widget Function(GoRouterState) editViewBuilder,
  }) {
    return GoRoute(
      path: basePath,
      builder: (context, state) => listView,
      routes: [
        GoRoute(
          path: 'add',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => addView,
        ),
        GoRoute(
          path: 'edit',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => editViewBuilder(state),
        ),
      ],
    );
  }

  String? _redirectLogic(BuildContext context, GoRouterState state) {
    final loggedIn = authProvider.isLoggedIn;
    final userRole = authProvider.user?.role;
    final location = state.matchedLocation;

    if (!loggedIn && location != '/') return '/';

    if (loggedIn && location == '/') {
      switch (userRole) {
        case 'admin': return '/admin';
        case 'teacher': return '/teacher';
        case 'student': return '/student';
        default: return '/teacher';
      }
    }

    if (loggedIn && userRole != 'admin' && location.startsWith('/admin')) {
      return '/';
    }

    return null;
  }
}

class _ErrorPage extends StatelessWidget {
  final String message;
  const _ErrorPage({required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(child: Text(message)),
    );
  }
}
