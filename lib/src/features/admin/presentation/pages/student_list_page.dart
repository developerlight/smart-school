import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../domain/entities/student.dart';
import '../providers/student_provider.dart';
import '../providers/class_provider.dart'; // Import ClassProvider
import '../../../../shared/widgets/skeleton_card.dart';
import '../../../../shared/widgets/empty_state_widget.dart';

class StudentListPage extends StatefulWidget {
  const StudentListPage({super.key});

  @override
  State<StudentListPage> createState() => _StudentListPageState();
}

class _StudentListPageState extends State<StudentListPage> {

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

  Future<void> _showDeleteConfirmationDialog(StudentProvider provider, Student student) async {
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Konfirmasi Hapus'),
          content: Text('Yakin ingin menghapus data siswa ${student.name}?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Batal'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: theme.colorScheme.error, foregroundColor: theme.colorScheme.onError),
              child: const Text('Hapus'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      final success = await provider.deleteStudent(student.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Data siswa berhasil dihapus.' : provider.error ?? 'Gagal menghapus data.'),
            backgroundColor: success ? Colors.green : theme.colorScheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Siswa'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, size: 28),
            tooltip: 'Tambah Siswa',
            onPressed: () => context.go('/admin/manage-students/add'),
          ),
          const SizedBox(width: 8),
        ],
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
      itemBuilder: (context, index) => const SkeletonCard(height: 90),
    );
  }

  Widget _buildStudentListView() {
    final studentProvider = context.watch<StudentProvider>();
    
    if (studentProvider.students.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.people_outline,
        message: 'Belum Ada Data Siswa',
        details: 'Tekan tombol + untuk menambahkan siswa baru.',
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
                child: _buildStudentCard(student, studentProvider, Theme.of(context)),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStudentCard(Student student, StudentProvider studentProvider, ThemeData theme) {
    // -- PERBAIKAN: Menggunakan ClassProvider untuk mendapatkan nama kelas --
    final classProvider = context.watch<ClassProvider>();
    final studentClass = student.classId != null ? classProvider.findClassById(student.classId!) : null;
    final className = studentClass?.name ?? 'Tanpa Kelas';

    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      child: InkWell(
        onTap: () => context.go('/admin/manage-students/edit/${student.id}', extra: student),
        borderRadius: BorderRadius.circular(12.0),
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
            trailing: IconButton(
              icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
              tooltip: 'Hapus',
              onPressed: () => _showDeleteConfirmationDialog(studentProvider, student),
            ),
          ),
        ),
      ),
    );
  }
}
