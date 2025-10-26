import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../domain/entities/class.dart';
import '../../domain/entities/student.dart';
import '../providers/class_provider.dart';
import '../providers/student_provider.dart';
import '../../../../shared/widgets/skeleton_card.dart';
import '../../../../shared/widgets/empty_state_widget.dart';

class ClassDetailsPage extends StatefulWidget {
  final String classId;

  const ClassDetailsPage({super.key, required this.classId});

  @override
  State<ClassDetailsPage> createState() => _ClassDetailsPageState();
}

class _ClassDetailsPageState extends State<ClassDetailsPage> {

  Future<void> _showAddStudentDialog(Class currentClass) async {
    // Di sini kita tidak perlu meneruskan studentProvider karena dialog dapat mengaksesnya sendiri
    await showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AddStudentToClassDialog(classId: widget.classId);
      },
    );
  }

  Future<void> _showRemoveStudentConfirmation(Student student, Class currentClass) async {
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Konfirmasi'),
          content: Text('Yakin ingin mengeluarkan siswa "${student.name}" dari kelas "${currentClass.name}"?'),
          actions: <Widget>[
            TextButton(child: const Text('Batal'), onPressed: () => Navigator.of(dialogContext).pop(false)),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: theme.colorScheme.error, foregroundColor: theme.colorScheme.onError),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Keluarkan'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      final classProvider = context.read<ClassProvider>();
      // -- PERBAIKAN: Menyediakan StudentProvider saat memanggil removeStudentFromClass --
      final studentProvider = context.read<StudentProvider>();
      final success = await classProvider.removeStudentFromClass(widget.classId, student.id, studentProvider);
      
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(success ? 'Siswa berhasil dikeluarkan.' : classProvider.error ?? 'Gagal mengeluarkan siswa.'),
        backgroundColor: success ? Colors.green : theme.colorScheme.error,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final classProvider = context.watch<ClassProvider>();
    final currentClass = classProvider.findClassById(widget.classId);
    final theme = Theme.of(context);

    if (currentClass == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Kelas tidak ditemukan atau telah dihapus.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(currentClass.name, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          _buildHeader(currentClass, theme),
          Expanded(child: _buildStudentList(currentClass)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddStudentDialog(currentClass),
        icon: const Icon(Icons.person_add_alt_1_outlined),
        label: const Text('Tambah Siswa'),
      ),
    );
  }

  Widget _buildHeader(Class currentClass, ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Wali Kelas', style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onPrimaryContainer)),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.person_pin_circle_outlined, size: 28),
              const SizedBox(width: 12),
              Text(currentClass.homeroomTeacherName, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStudentList(Class currentClass) {
    final studentProvider = context.read<StudentProvider>();
    return StreamBuilder<List<Student>>(
      stream: studentProvider.getStudentsByClassId(widget.classId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingSkeleton();
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error memuat data siswa: ${snapshot.error}'));
        }
        final students = snapshot.data ?? [];

        if (students.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.school_outlined,
            message: 'Kelas Ini Masih Kosong',
            details: 'Tambahkan siswa ke kelas ini dengan menekan tombol \'Tambah Siswa\' di bawah.',
          );
        }

        return AnimationLimiter(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            itemCount: students.length,
            itemBuilder: (context, index) {
              final student = students[index];
              return AnimationConfiguration.staggeredList(
                position: index,
                duration: const Duration(milliseconds: 375),
                child: SlideAnimation(
                  verticalOffset: 50.0,
                  child: FadeInAnimation(child: _buildStudentCard(student, currentClass)),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildLoadingSkeleton() {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: 4,
      itemBuilder: (context, index) => const SkeletonCard(height: 80),
    );
  }

  Widget _buildStudentCard(Student student, Class currentClass) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.secondaryContainer,
          child: Text(student.name.isNotEmpty ? student.name[0].toUpperCase() : 'S', style: TextStyle(color: theme.colorScheme.onSecondaryContainer, fontWeight: FontWeight.bold)),
        ),
        title: Text(student.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('NIS: ${student.nis}'),
        trailing: IconButton(
          icon: Icon(Icons.person_remove_outlined, color: theme.colorScheme.error),
          tooltip: 'Keluarkan dari Kelas',
          onPressed: () => _showRemoveStudentConfirmation(student, currentClass),
        ),
      ),
    );
  }
}

class AddStudentToClassDialog extends StatefulWidget {
  final String classId;
  // studentProvider tidak perlu lagi diteruskan karena kita bisa mendapatkannya dari context
  const AddStudentToClassDialog({super.key, required this.classId});

  @override
  State<AddStudentToClassDialog> createState() => _AddStudentToClassDialogState();
}

class _AddStudentToClassDialogState extends State<AddStudentToClassDialog> {
  final List<String> _selectedStudentIds = [];
  bool _isSaving = false;

  void _onStudentSelected(bool? selected, String studentId) {
    setState(() {
      if (selected == true) {
        _selectedStudentIds.add(studentId);
      } else {
        _selectedStudentIds.remove(studentId);
      }
    });
  }

  Future<void> _onSave() async {
    if (_selectedStudentIds.isEmpty || !mounted) return;
    
    setState(() => _isSaving = true);
    
    final classProvider = context.read<ClassProvider>();
    // -- PERBAIKAN: Menyediakan StudentProvider saat memanggil addStudentsToClass --
    final studentProvider = context.read<StudentProvider>();
    final success = await classProvider.addStudentsToClass(widget.classId, _selectedStudentIds, studentProvider);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(success ? 'Siswa berhasil ditambahkan.' : classProvider.error ?? 'Gagal menambahkan siswa.'),
        backgroundColor: success ? Colors.green : Theme.of(context).colorScheme.error,
      ));
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Mengambil studentProvider dari context di dalam build method
    final studentProvider = context.read<StudentProvider>();

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Pilih Siswa'),
      content: SizedBox(
        width: double.maxFinite,
        child: StreamBuilder<List<Student>>(
          stream: studentProvider.getUnassignedStudents(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return const Center(child: Text('Gagal memuat daftar siswa.'));
            }
            final unassignedStudents = snapshot.data ?? [];

            if (unassignedStudents.isEmpty) {
              return const EmptyStateWidget(
                icon: Icons.no_accounts,
                message: 'Tidak Ada Siswa Tersedia',
                details: 'Semua siswa sudah terdaftar di dalam kelas.',
              );
            }

            return ListView.builder(
              shrinkWrap: true,
              itemCount: unassignedStudents.length,
              itemBuilder: (context, index) {
                final student = unassignedStudents[index];
                final isSelected = _selectedStudentIds.contains(student.id);
                return CheckboxListTile(
                  title: Text(student.name),
                  subtitle: Text('NIS: ${student.nis}'),
                  value: isSelected,
                  onChanged: (bool? selected) => _onStudentSelected(selected, student.id),
                  activeColor: theme.colorScheme.primary,
                );
              },
            );
          },
        ),
      ),
      actions: <Widget>[
        TextButton(child: const Text('Batal'), onPressed: () => Navigator.of(context).pop()),
        ElevatedButton(
          onPressed: _selectedStudentIds.isEmpty || _isSaving ? null : _onSave,
          child: _isSaving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Simpan'),
        ),
      ],
    );
  }
}
