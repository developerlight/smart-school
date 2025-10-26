import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../../admin/domain/entities/student.dart';
import '../../../admin/presentation/providers/student_provider.dart';
import '../../../admin/presentation/providers/class_provider.dart'; // Import ClassProvider
import '../../../../shared/widgets/skeleton_card.dart';
import '../../../../shared/widgets/empty_state_widget.dart';

class TeacherStudentListPage extends StatefulWidget {
  const TeacherStudentListPage({super.key});

  @override
  State<TeacherStudentListPage> createState() => _TeacherStudentListPageState();
}

class _TeacherStudentListPageState extends State<TeacherStudentListPage> {
  late Future<void> _dataFuture;

  @override
  void initState() {
    super.initState();
    _dataFuture = _fetchAllData();
  }

  Future<void> _fetchAllData() async {
    // Fetch all necessary data in parallel
    await Future.wait([
      context.read<StudentProvider>().fetchStudents(),
      context.read<ClassProvider>().fetchClasses(),
    ]);
  }

  void _refreshData() {
    setState(() {
      _dataFuture = _fetchAllData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Semua Siswa'),
      ),
      body: RefreshIndicator(
        onRefresh: () async => _refreshData(),
        child: FutureBuilder(
          future: _dataFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildLoadingSkeleton();
            }
            if (snapshot.hasError) {
              return Center(child: Text('Gagal memuat data: ${snapshot.error}'));
            }
            return _buildStudentListView();
          },
        ),
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: 8,
      itemBuilder: (context, index) => const SkeletonCard(),
    );
  }

  Widget _buildStudentListView() {
    final studentProvider = context.watch<StudentProvider>();
    
    if (studentProvider.students.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.people_outline,
        message: 'Belum Ada Data Siswa',
        details: 'Saat ini belum ada data siswa yang terdaftar di sekolah.',
      );
    }

    return AnimationLimiter(
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: studentProvider.students.length,
        itemBuilder: (context, index) {
          final student = studentProvider.students[index];
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 375),
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: _buildStudentCard(student, Theme.of(context)),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStudentCard(Student student, ThemeData theme) {
    // -- PERBAIKAN: Menggunakan ClassProvider untuk mendapatkan nama kelas --
    final classProvider = context.watch<ClassProvider>();
    final studentClass = student.classId != null ? classProvider.findClassById(student.classId!) : null;
    final className = studentClass?.name ?? 'Tanpa Kelas';

    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ListTile(
          leading: CircleAvatar(
            radius: 28,
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Text(
              student.name.isNotEmpty ? student.name[0].toUpperCase() : 'S',
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          title: Text(student.name, style: const TextStyle(fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text('NIS: ${student.nis} | Kelas: $className', maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ),
    );
  }
}
