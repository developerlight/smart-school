import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../providers/class_provider.dart';
import '../../domain/entities/class.dart';
import '../../../../shared/widgets/skeleton_card.dart';

class ClassListPage extends StatefulWidget {
  const ClassListPage({super.key});

  @override
  State<ClassListPage> createState() => _ClassListPageState();
}

class _ClassListPageState extends State<ClassListPage> {
  String? _deletingClassId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClassProvider>().fetchClasses();
    });
  }

  // Navigasi ke halaman detail kelas
  void _navigateToDetailPage(String classId) {
    context.go('/admin/manage-classes/$classId');
  }

  // Navigasi ke halaman edit kelas
  void _navigateToEditPage(Class classData) {
    context.go('/admin/manage-classes/edit', extra: classData);
  }

  Future<void> _showDeleteConfirmationDialog(Class classData) async {
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Konfirmasi Hapus'),
          content: Text('Yakin ingin menghapus kelas "${classData.name}"? Tindakan ini akan menghapus kelas dan memperbarui data semua siswa terkait.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Batal'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.error,
                foregroundColor: theme.colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      setState(() => _deletingClassId = classData.id);
      
      final provider = context.read<ClassProvider>();
      final success = await provider.deleteClass(classData.id);
      final scaffoldMessenger = ScaffoldMessenger.of(context);

      if (mounted) {
        scaffoldMessenger.showSnackBar(SnackBar(
          content: Text(success ? 'Kelas "${classData.name}" berhasil dihapus.' : provider.error ?? 'Gagal menghapus kelas.'),
          backgroundColor: success ? Colors.green : theme.colorScheme.error,
        ));
        setState(() => _deletingClassId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClassProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Kelas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, size: 28),
            tooltip: 'Tambah Kelas Baru',
            onPressed: () => context.go('/admin/manage-classes/add'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.fetchClasses(),
        child: _buildBody(provider, theme),
      ),
    );
  }

  Widget _buildBody(ClassProvider provider, ThemeData theme) {
    if (provider.isLoading && provider.classes.isEmpty) {
      return _buildLoadingSkeleton();
    }
    if (provider.error != null && provider.classes.isEmpty) {
      return Center(child: Text(provider.error!));
    }
    if (provider.classes.isEmpty) {
      return _buildEmptyState(theme);
    }
    return _buildClassList(provider.classes, theme);
  }

  Widget _buildLoadingSkeleton() {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: 5,
      itemBuilder: (context, index) => const SkeletonCard(),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.class_outlined, size: 80, color: theme.colorScheme.secondary.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text('Belum Ada Kelas', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('Tekan tombol + untuk membuat kelas baru.', textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }

  Widget _buildClassList(List<Class> classes, ThemeData theme) {
    return AnimationLimiter(
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        itemCount: classes.length,
        itemBuilder: (context, index) {
          final classData = classes[index];
          return AnimationConfiguration.staggeredList(
            position: index, 
            duration: const Duration(milliseconds: 400), 
            child: SlideAnimation(
              verticalOffset: 70.0, 
              child: FadeInAnimation(child: _buildClassCard(classData, theme))
            )
          );
        },
      ),
    );
  }

  Widget _buildClassCard(Class classData, ThemeData theme) {
    final isBeingDeleted = _deletingClassId == classData.id;
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Stack(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16.0),
            // -- PERUBAHAN AKSI ONTAP --
            onTap: () => _navigateToDetailPage(classData.id),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(classData.name, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Chip(
                    avatar: const Icon(Icons.person_pin_circle_outlined, size: 18),
                    label: Text('Wali: ${classData.homeroomTeacherName}'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(children: [
                        Icon(Icons.group_outlined, color: theme.colorScheme.secondary, size: 20),
                        const SizedBox(width: 8),
                        Text('${classData.studentIds.length} Siswa'),
                      ]),
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        IconButton(
                          icon: Icon(Icons.edit_outlined, color: theme.colorScheme.secondary),
                          tooltip: 'Edit Kelas',
                          onPressed: () => _navigateToEditPage(classData),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                          tooltip: 'Hapus Kelas',
                          onPressed: () => _showDeleteConfirmationDialog(classData),
                        ),
                      ]),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (isBeingDeleted)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: const Center(child: CircularProgressIndicator(color: Colors.white)),
              ),
            ),
        ],
      ),
    );
  }
}
