import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/domain/entities/user.dart';
import '../../../admin/presentation/providers/class_provider.dart';
import '../../../admin/presentation/providers/student_provider.dart';
import '../../../admin/domain/entities/class.dart';
import '../../../admin/domain/entities/student.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/skeleton_card.dart';

class TeacherHomePage extends StatefulWidget {
  const TeacherHomePage({super.key});

  @override
  State<TeacherHomePage> createState() => _TeacherHomePageState();
}

class _TeacherHomePageState extends State<TeacherHomePage> {
  late Future<void> _classDataFuture;

  @override
  void initState() {
    super.initState();
    _classDataFuture = _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      final classProvider = context.read<ClassProvider>();
      // Hanya fetch data kelas wali, data siswa akan di-handle oleh StreamBuilder
      await classProvider.getClassByHomeroomTeacher(user.uid);
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _classDataFuture = _loadInitialData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dasbor Guru'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            tooltip: 'Logout',
            onPressed: () => authProvider.logout(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: FutureBuilder<void>(
          future: _classDataFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildLoadingState();
            }
            if (snapshot.hasError) {
              return const Center(child: Text('Terjadi kesalahan saat memuat data kelas.'));
            }

            final homeroomClass = context.watch<ClassProvider>().homeroomClass;

            if (homeroomClass == null) {
              return const EmptyStateWidget(
                icon: Icons.class_outlined,
                message: 'Anda Belum Menjadi Wali Kelas',
                details: 'Saat ini Anda belum ditugaskan sebagai wali kelas. Hubungi admin untuk informasi lebih lanjut.',
              );
            }

            return _buildDashboard(context, user, homeroomClass, theme);
          },
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: const [
        SkeletonCard(),
        SizedBox(height: 24),
        SkeletonCard(),
        SizedBox(height: 24),
        SkeletonCard(),
        SizedBox(height: 16),
        SkeletonCard(),
        SkeletonCard(),
      ],
    );
  }

  Widget _buildDashboard(BuildContext context, User? user, Class homeroomClass, ThemeData theme) {
    final studentProvider = context.read<StudentProvider>();

    // -- PERBAIKAN: StreamBuilder dipusatkan di sini --
    return StreamBuilder<List<Student>>(
      stream: studentProvider.getStudentsByClassIdStream(homeroomClass.id),
      builder: (context, snapshot) {
        final students = snapshot.data ?? [];
        
        Widget studentContent;
        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          studentContent = _buildStudentListSkeleton();
        } else if (snapshot.hasError) {
          studentContent = const Center(child: Text('Gagal memuat daftar siswa.'));
        } else {
          studentContent = _buildStudentList(context, students);
        }

        return ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildWelcomeHeader(user?.name, theme),
            const SizedBox(height: 24),
            _buildClassInfoCard(homeroomClass, students.length, theme), // Pass student count
            const SizedBox(height: 24),
            Text('Daftar Siswa Kelas ${homeroomClass.name}', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 16),
            studentContent, // Pass student list
          ],
        );
      },
    );
  }

  Widget _buildWelcomeHeader(String? teacherName, ThemeData theme) {
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            Icon(Icons.school, size: 40, color: theme.colorScheme.onPrimaryContainer),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selamat Datang, ${teacherName ?? 'Guru'}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Dasbor wali kelas Anda sudah siap.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -- PERBAIKAN: Menerima studentCount sebagai parameter --
  Widget _buildClassInfoCard(Class homeroomClass, int studentCount, ThemeData theme) {
    return Card(
      elevation: 2.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Kelas Wali Anda', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(homeroomClass.name, style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.group, color: theme.colorScheme.secondary, size: 20),
                const SizedBox(width: 8),
                Text('$studentCount Siswa Terdaftar', style: theme.textTheme.bodyLarge),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildStudentListSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        SkeletonCard(),
        SizedBox(height: 10),
        SkeletonCard(),
        SizedBox(height: 10),
        SkeletonCard(),
      ],
    );
  }

  // -- PERBAIKAN: Menerima List<Student> dan menghapus StreamBuilder --
  Widget _buildStudentList(BuildContext context, List<Student> students) {
    if (students.isEmpty) {
      return const EmptyStateWidget(message: 'Belum Ada Siswa', details: 'Kelas ini belum memiliki siswa.');
    }

    return AnimationLimiter(
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: students.length,
        itemBuilder: (context, index) {
          final student = students[index];
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 375),
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(child: _buildStudentTile(student, context)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStudentTile(Student student, BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 10.0),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.secondaryContainer,
          child: Text(student.name.isNotEmpty ? student.name[0].toUpperCase() : '', style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.onSecondaryContainer)),
        ),
        title: Text(student.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('NIS: ${student.nis}'),
      ),
    );
  }
}
