import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../domain/entities/student.dart';
import '../providers/student_provider.dart';
import '../providers/class_provider.dart';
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
    final studentProvider = context.read<StudentProvider>();
    final classProvider = context.read<ClassProvider>();
    await Future.wait([
      studentProvider.fetchStudents(),
      classProvider.fetchClasses(),
    ]);
  }

  Future<void> _refreshData() async {
    setState(() {
      _dataFuture = _fetchAllData();
    });
    await _dataFuture;
  }

  // PERBAIKAN: Menggunakan Future<Object?> yang dikembalikan oleh context.push()
  Future<void> _navigateAndRefresh(Future<Object?> Function() navigateAction) async {
    // Tunggu hingga halaman add/edit ditutup (di-pop).
    await navigateAction();
    // Setelah kembali, muat ulang data.
    _refreshData();
  }

  Future<void> _showDeleteConfirmationDialog(StudentProvider studentProvider, Student student) async {
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Konfirmasi Hapus'),
          content: Text('Yakin ingin menghapus data siswa ${student.name}? Ini juga akan mengeluarkannya dari kelas manapun.'),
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
      final classProvider = context.read<ClassProvider>();
      final scaffoldMessenger = ScaffoldMessenger.of(context);
      final success = await studentProvider.deleteStudent(student.id, classProvider);
      if (mounted) {
        scaffoldMessenger.showSnackBar(
          SnackBar(
            content: Text(success ? 'Data siswa berhasil dihapus.' : studentProvider.error ?? 'Gagal menghapus data.'),
            backgroundColor: success ? Colors.green : theme.colorScheme.error,
          ),
        );
        if (success) {
          _refreshData();
        }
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
            // PERBAIKAN: Menggunakan context.push() yang mengembalikan Future
            onPressed: () => _navigateAndRefresh(() => context.push('/admin/manage-students/add')),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: FutureBuilder(
          future: _dataFuture, 
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildLoadingSkeleton();
            }
            if (snapshot.hasError) {
              return Center(child: Text('Gagal memuat data awal: ${snapshot.error}'));
            }

            return Consumer<StudentProvider>(
              builder: (context, studentProvider, child) {
                if (studentProvider.isLoading && studentProvider.students.isEmpty) {
                  return _buildLoadingSkeleton();
                }
                if (studentProvider.students.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.people_outline,
                    message: 'Belum Ada Data Siswa',
                    details: 'Tekan tombol + untuk menambahkan siswa baru.',
                  );
                }
                return _buildStudentListView(studentProvider);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: 8,
      itemBuilder: (context, index) => const SkeletonCard(height: 110),
    );
  }

  Widget _buildStudentListView(StudentProvider studentProvider) {
    return Consumer<ClassProvider>(
      builder: (context, classProvider, child) {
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
                    child: _buildStudentCard(student, studentProvider, classProvider, Theme.of(context)),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildStudentCard(Student student, StudentProvider studentProvider, ClassProvider classProvider, ThemeData theme) {
    final studentClass = student.classId != null ? classProvider.findClassById(student.classId!) : null;
    final bool hasClass = studentClass != null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: InkWell(
        // PERBAIKAN: Menggunakan context.push() yang mengembalikan Future
        onTap: () => _navigateAndRefresh(() => context.push('/admin/manage-students/edit', extra: student)),
        borderRadius: BorderRadius.circular(12.0),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(
                  student.name.isNotEmpty ? student.name[0].toUpperCase() : 'S',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.name,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'NIS: ${student.nis}',
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.textTheme.bodySmall?.color),
                    ),
                    const SizedBox(height: 8),
                    Chip(
                      avatar: Icon(
                        hasClass ? Icons.class_outlined : Icons.do_not_disturb_on_outlined,
                        size: 16,
                        color: hasClass ? theme.colorScheme.secondary : theme.colorScheme.onSurface.withAlpha(153),
                      ),
                      label: Text(
                        hasClass ? studentClass.name : 'Tanpa Kelas',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      backgroundColor: hasClass ? theme.colorScheme.secondaryContainer.withAlpha(128) : theme.colorScheme.surfaceContainerHighest,
                      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 0),
                      labelPadding: const EdgeInsets.only(left: 4.0),
                      side: BorderSide.none,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ],
                ), 
              ),
              IconButton(
                icon: Icon(Icons.delete_outline, color: theme.colorScheme.error, size: 24),
                tooltip: 'Hapus',
                onPressed: () => _showDeleteConfirmationDialog(studentProvider, student),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
