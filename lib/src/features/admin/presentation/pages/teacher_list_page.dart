import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../providers/teacher_provider.dart';
import '../../domain/entities/teacher.dart';
import '../../../../shared/widgets/skeleton_card.dart';

class TeacherListPage extends StatefulWidget {
  const TeacherListPage({super.key});

  @override
  State<TeacherListPage> createState() => _TeacherListPageState();
}

class _TeacherListPageState extends State<TeacherListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.read<TeacherProvider>().teachers.isEmpty) {
        context.read<TeacherProvider>().fetchTeachers();
      }
    });
  }

  Future<void> _showDeleteConfirmationDialog(TeacherProvider provider, Teacher teacher) async {
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Konfirmasi Hapus'),
          content: Text('Yakin ingin menghapus data guru ${teacher.name}?'),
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
      await provider.deleteTeacher(teacher.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Data guru ${teacher.name} berhasil dihapus.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TeacherProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Guru'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, size: 28),
            tooltip: 'Tambah Guru',
            onPressed: () => context.go('/admin/manage-teachers/add'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.fetchTeachers(),
        child: _buildBody(provider, theme),
      ),
    );
  }

  Widget _buildBody(TeacherProvider provider, ThemeData theme) {
    if (provider.isLoading && provider.teachers.isEmpty) {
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
                child: FadeInAnimation(child: SkeletonCard()),
              ),
            );
          },
        ),
      );
    }

    if (provider.teachers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.school_outlined, size: 80, color: theme.colorScheme.secondary.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text('Belum Ada Data Guru', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Tekan tombol + untuk menambahkan guru baru.',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }

    return AnimationLimiter(
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: provider.teachers.length,
        itemBuilder: (context, index) {
          final teacher = provider.teachers[index];
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 375),
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: _buildTeacherCard(teacher, provider, theme),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTeacherCard(Teacher teacher, TeacherProvider provider, ThemeData theme) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      child: InkWell(
        onTap: () => context.go('/admin/manage-teachers/edit/${teacher.id}', extra: teacher),
        borderRadius: BorderRadius.circular(12.0),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: ListTile(
            leading: CircleAvatar(
              radius: 28,
              backgroundColor: theme.colorScheme.secondaryContainer,
              child: Icon(
                Icons.school_outlined,
                color: theme.colorScheme.onSecondaryContainer,
              ),
            ),
            title: Text(teacher.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text('NIK: ${teacher.nik}', maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: IconButton(
              icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
              tooltip: 'Hapus',
              onPressed: () => _showDeleteConfirmationDialog(provider, teacher),
            ),
          ),
        ),
      ),
    );
  }
}
