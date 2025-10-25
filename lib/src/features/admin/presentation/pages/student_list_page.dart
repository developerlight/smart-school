import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../domain/entities/student.dart';
import '../providers/student_provider.dart';
import '../../../shared/widgets/skeleton_card.dart'; // Import SkeletonCard

class StudentListPage extends StatefulWidget {
  const StudentListPage({super.key});

  @override
  State<StudentListPage> createState() => _StudentListPageState();
}

class _StudentListPageState extends State<StudentListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Hanya fetch jika daftar siswa kosong, untuk menghindari reload yang tidak perlu
      if (context.read<StudentProvider>().students.isEmpty) {
        context.read<StudentProvider>().fetchStudents();
      }
    });
  }

  Future<void> _showDeleteConfirmationDialog(
    BuildContext context,
    StudentProvider provider,
    Student student,
  ) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: Text('Yakin ingin menghapus data siswa ${student.name}?'),
          actions: <Widget>[
            TextButton(child: const Text('Batal'), onPressed: () => Navigator.of(dialogContext).pop()),
            TextButton(
              child: const Text('Hapus'),
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                await provider.deleteStudent(student.id);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Data siswa berhasil dihapus.')),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudentProvider>();
    final theme = Theme.of(context);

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
        onRefresh: () => provider.fetchStudents(),
        child: _buildBody(provider, theme),
      ),
    );
  }

  Widget _buildBody(StudentProvider provider, ThemeData theme) {
    // Tampilkan Skeleton Loading
    if (provider.isLoading && provider.students.isEmpty) {
      return AnimationLimiter(
        child: ListView.builder(
          itemCount: 8,
          itemBuilder: (context, index) {
            return AnimationConfiguration.staggeredList(
              position: index,
              duration: const Duration(milliseconds: 375),
              child: const SlideAnimation(
                verticalOffset: 50.0,
                child: FadeInAnimation(
                  child: SkeletonCard(),
                ),
              ),
            );
          },
        ),
      );
    }

    // Tampilkan Pesan Jika Kosong
    if (provider.students.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text(
              'Belum Ada Data Siswa',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Tekan tombol + untuk menambahkan siswa baru.',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    // Tampilkan Daftar Siswa dengan Animasi
    return AnimationLimiter(
      child: ListView.builder(
        itemCount: provider.students.length,
        itemBuilder: (context, index) {
          final student = provider.students[index];
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 375),
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: _buildStudentCard(student, provider, theme),
              ),
            ),
          );
        },
      ),
    );
  }

  // Kartu Siswa dengan Desain Modern
  Widget _buildStudentCard(Student student, StudentProvider provider, ThemeData theme) {
    return GestureDetector(
      onTap: () => context.go('/admin/manage-students/edit/${student.id}', extra: student),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                child: Text(
                  student.name.substring(0, 1).toUpperCase(),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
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
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'NIS: ${student.nis}',
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                     const SizedBox(height: 2),
                    Text(
                      'Kelas: ${student.studentClass}',
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                tooltip: 'Hapus',
                onPressed: () => _showDeleteConfirmationDialog(context, provider, student),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
