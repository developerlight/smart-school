import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../domain/entities/class.dart';
import '../providers/class_provider.dart';
import '../providers/student_provider.dart';
import '../../../../shared/widgets/skeleton_card.dart';
import '../../../../shared/widgets/empty_state_widget.dart';

class ClassListPage extends StatefulWidget {
  const ClassListPage({super.key});

  @override
  State<ClassListPage> createState() => _ClassListPageState();
}

class _ClassListPageState extends State<ClassListPage> {
  late Future<void> _fetchDataFuture;
  String? _deletingClassId;

  @override
  void initState() {
    super.initState();
    _fetchDataFuture = _fetchAllData();
  }

  Future<void> _fetchAllData() {
    final classProvider = context.read<ClassProvider>();
    final studentProvider = context.read<StudentProvider>();
    return Future.wait([
      classProvider.fetchClasses(),
      studentProvider.fetchStudents(),
    ]);
  }

  Future<void> _refreshData() async {
    await _fetchAllData();
  }

  Future<void> _showDeleteConfirmationDialog(Class classData) async {
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Konfirmasi Hapus'),
          content: Text('Yakin ingin menghapus kelas "${classData.name}"? Semua siswa di dalamnya akan dikeluarkan.'),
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
      
      final classProvider = context.read<ClassProvider>();
      final studentProvider = context.read<StudentProvider>();
      final success = await classProvider.deleteClass(classData.id, studentProvider);
      final scaffoldMessenger = ScaffoldMessenger.of(context);

      if (mounted) {
        scaffoldMessenger.showSnackBar(SnackBar(
          content: Text(success ? 'Kelas "${classData.name}" berhasil dihapus.' : classProvider.error ?? 'Gagal menghapus kelas.'),
          backgroundColor: success ? Colors.green : theme.colorScheme.error,
        ));
        // Tidak perlu setState karena Consumer akan menangani update
        _deletingClassId = null;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Kelas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, size: 28),
            tooltip: 'Tambah Kelas',
            onPressed: () => context.go('/admin/manage-classes/add'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        // -- PERBAIKAN: Menggunakan FutureBuilder untuk loading awal, lalu serahkan ke Consumer --
        child: FutureBuilder(
          future: _fetchDataFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildLoadingSkeleton();
            }
            if (snapshot.hasError) {
              return Center(child: Text('Gagal memuat data awal: ${snapshot.error}'));
            }

            // Setelah loading awal, Consumer<ClassProvider> mengambil alih
            return Consumer<ClassProvider>(
              builder: (context, classProvider, child) {
                if (classProvider.isLoading && classProvider.classes.isEmpty) {
                  return _buildLoadingSkeleton();
                }
                if (classProvider.classes.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.class_outlined,
                    message: 'Belum Ada Kelas',
                    details: 'Tekan tombol + di pojok kanan atas untuk membuat kelas baru.',
                  );
                }
                return _buildClassList(classProvider, theme);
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
      itemCount: 5,
      itemBuilder: (context, index) => const SkeletonCard(height: 150),
    );
  }

  Widget _buildClassList(ClassProvider classProvider, ThemeData theme) {
    // -- PERBAIKAN: Bungkus dengan Consumer<StudentProvider> agar jumlah siswa juga update --
    return Consumer<StudentProvider>(
      builder: (context, studentProvider, child) {
        return AnimationLimiter(
          child: ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: classProvider.classes.length,
            itemBuilder: (BuildContext context, int index) {
              final classData = classProvider.classes[index];
              final isDeleting = _deletingClassId == classData.id;
              return AnimationConfiguration.staggeredList(
                position: index,
                duration: const Duration(milliseconds: 375),
                child: SlideAnimation(
                  verticalOffset: 50.0,
                  child: FadeInAnimation(
                    child: _buildClassCard(classData, isDeleting, theme),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildClassCard(Class classData, bool isDeleting, ThemeData theme) {
    // Menghitung jumlah siswa dari classData.studentIds untuk data yang paling akurat
    final studentCount = classData.studentIds.length;

    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      elevation: 4.0,
      shadowColor: theme.colorScheme.primary.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      child: Opacity(
        opacity: isDeleting ? 0.5 : 1.0,
        child: InkWell(
          borderRadius: BorderRadius.circular(16.0),
          onTap: () => context.go('/admin/manage-classes/details/${classData.id}'),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(classData.name, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8.0),
                _buildInfoChip(theme, Icons.person_outline, 'Wali Kelas', classData.homeroomTeacherName),
                const SizedBox(height: 8.0),
                _buildInfoChip(theme, Icons.people_alt_outlined, 'Jumlah Siswa', '$studentCount siswa'),
                const SizedBox(height: 12.0),
                isDeleting
                    ? const Center(child: CircularProgressIndicator())
                    : _buildActionButtons(classData, theme),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(ThemeData theme, IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.onSurface.withOpacity(0.7)),
        const SizedBox(width: 8),
        Text('$label:', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(width: 4),
        Expanded(child: Text(value, style: theme.textTheme.bodyMedium, overflow: TextOverflow.ellipsis)),
      ],
    );
  }

  Widget _buildActionButtons(Class classData, ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        IconButton(
          icon: Icon(Icons.edit_outlined, color: theme.colorScheme.secondary),
          tooltip: 'Edit Kelas',
          onPressed: () => context.go('/admin/manage-classes/edit', extra: classData),
        ),
        IconButton(
          icon: Icon(Icons.delete_sweep_outlined, color: theme.colorScheme.error),
          tooltip: 'Hapus Kelas',
          onPressed: () => _showDeleteConfirmationDialog(classData),
        ),
      ],
    );
  }
}
