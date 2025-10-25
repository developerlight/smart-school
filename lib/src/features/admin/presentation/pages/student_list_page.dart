import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../domain/entities/student.dart';
import '../providers/student_provider.dart';
import '../../../../shared/widgets/skeleton_card.dart';

class StudentListPage extends StatefulWidget {
  const StudentListPage({super.key});

  @override
  State<StudentListPage> createState() => _StudentListPageState();
}

class _StudentListPageState extends State<StudentListPage> {
  @override
  void initState() {
    super.initState();
    // Pindahkan pemanggilan fetch ke post-frame callback
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Hanya fetch jika daftar kosong untuk menghindari fetch berulang
      if (context.read<StudentProvider>().students.isEmpty) {
        context.read<StudentProvider>().fetchStudents();
      }
    });
  }

  // Dialog konfirmasi hapus dengan gaya yang lebih baik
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
              style: ElevatedButton.styleFrom(backgroundColor: theme.colorScheme.error),
              child: const Text('Hapus'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await provider.deleteStudent(student.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Data siswa ${student.name} berhasil dihapus.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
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
    // Tampilkan skeleton loading jika sedang memuat dan daftar masih kosong
    if (provider.isLoading && provider.students.isEmpty) {
      return AnimationLimiter(
        child: ListView.builder(
          padding: const EdgeInsets.all(16.0),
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

    // Tampilkan pesan jika daftar kosong
    if (provider.students.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 80, color: theme.colorScheme.secondary.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text('Belum Ada Data Siswa', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Tekan tombol + untuk menambahkan siswa baru.',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }

    // Tampilkan daftar siswa
    return AnimationLimiter(
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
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

  // Widget untuk Card siswa dengan gaya baru
  Widget _buildStudentCard(Student student, StudentProvider provider, ThemeData theme) {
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
            title: Text(student.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text('NIS: ${student.nis} | Kelas: ${student.studentClass}', maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: IconButton(
              icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
              tooltip: 'Hapus',
              onPressed: () => _showDeleteConfirmationDialog(provider, student),
            ),
          ),
        ),
      ),
    );
  }
}
