import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../domain/entities/teacher.dart';
import '../providers/teacher_provider.dart';
import '../../../../shared/widgets/skeleton_card.dart';
import '../../../../shared/widgets/empty_state_widget.dart';

class TeacherListPage extends StatefulWidget {
  const TeacherListPage({super.key});

  @override
  State<TeacherListPage> createState() => _TeacherListPageState();
}

class _TeacherListPageState extends State<TeacherListPage> {
  late Future<void> _fetchDataFuture;

  @override
  void initState() {
    super.initState();
    _fetchDataFuture = _fetchInitialData();
  }

  Future<void> _fetchInitialData() {
    // Menggunakan context.read karena ini di luar build method
    return context.read<TeacherProvider>().fetchTeachers();
  }

  Future<void> _refreshData() async {
    await _fetchInitialData();
  }

  Future<void> _showDeleteConfirmationDialog(TeacherProvider provider, Teacher teacher) async {
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Konfirmasi Hapus'),
          content: Text('Yakin ingin menghapus data guru ${teacher.name}? Tindakan ini tidak dapat dibatalkan.'),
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
      final success = await provider.deleteTeacher(teacher.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Data guru berhasil dihapus.' : provider.error ?? 'Gagal menghapus data guru.'),
            backgroundColor: success ? Colors.green : theme.colorScheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
        onRefresh: _refreshData,
        child: FutureBuilder(
          future: _fetchDataFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildLoadingSkeleton();
            }
            if (snapshot.hasError) {
              return Center(child: Text('Gagal memuat data: ${snapshot.error}'));
            }
            return Consumer<TeacherProvider>(
              builder: (ctx, provider, child) => _buildBody(provider, theme),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(TeacherProvider provider, ThemeData theme) {
    if (provider.isLoading && provider.teachers.isEmpty) {
      return _buildLoadingSkeleton();
    }
    if (provider.teachers.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.school_outlined,
        message: 'Belum Ada Data Guru',
        details: 'Tekan tombol + di pojok kanan atas untuk menambahkan guru baru.',
      );
    }
    return _buildTeacherList(provider, theme);
  }

  Widget _buildLoadingSkeleton() {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: 8,
      itemBuilder: (context, index) => const SkeletonCard(height: 100),
    );
  }

  Widget _buildTeacherList(TeacherProvider provider, ThemeData theme) {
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
      margin: const EdgeInsets.only(bottom: 12.0),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: InkWell(
        // -- PERBAIKAN FINAL: Memastikan navigasi yang benar tanpa ID di path --
        onTap: () => context.go('/admin/manage-teachers/edit', extra: teacher),
        borderRadius: BorderRadius.circular(12.0),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(
                  teacher.name.isNotEmpty ? teacher.name.substring(0, 2).toUpperCase() : 'G',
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
                      teacher.name,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'NIK: ${teacher.nik}',
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.textTheme.bodySmall?.color),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.delete_outline, color: theme.colorScheme.error, size: 24),
                tooltip: 'Hapus',
                onPressed: () => _showDeleteConfirmationDialog(provider, teacher),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
