import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/class.dart';
import '../providers/class_provider.dart';
import '../providers/teacher_provider.dart';

class EditClassPage extends StatefulWidget {
  final Class currentClass;

  const EditClassPage({super.key, required this.currentClass});

  @override
  State<EditClassPage> createState() => _EditClassPageState();
}

class _EditClassPageState extends State<EditClassPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  String? _selectedTeacherId;
  late Future<void> _fetchTeachersFuture;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentClass.name);
    _selectedTeacherId = widget.currentClass.homeroomTeacherId;
    _fetchTeachersFuture = _fetchTeachers();
  }

  Future<void> _fetchTeachers() async {
    final provider = context.read<TeacherProvider>();
    if (provider.teachers.isEmpty) {
      await provider.fetchTeachers();
    }
    if (!mounted) return;
    if (!context.read<TeacherProvider>().teachers.any((t) => t.id == _selectedTeacherId)) {
      _selectedTeacherId = null;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    final classProvider = context.read<ClassProvider>();
    final teacherProvider = context.read<TeacherProvider>();
    
    // PERBAIKAN: Ambil referensi sebelum operasi async
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final selectedTeacher = teacherProvider.teachers.firstWhere(
      (t) => t.id == _selectedTeacherId,
      orElse: () => throw Exception('Guru tidak ditemukan'),
    );

    final updatedClass = Class(
      id: widget.currentClass.id,
      name: _nameController.text.trim(),
      homeroomTeacherId: selectedTeacher.id,
      homeroomTeacherName: selectedTeacher.name,
      studentIds: widget.currentClass.studentIds,
    );

    final success = await classProvider.updateClass(updatedClass);
    
    // PERBAIKAN: Periksa mounted setelah operasi async
    if (!mounted) return;

    if (success) {
      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text('Kelas "${updatedClass.name}" berhasil diperbarui.')),
      );
      navigator.pop();
    } else {
      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text(classProvider.error ?? 'Gagal memperbarui kelas.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final classProvider = context.watch<ClassProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Kelas')),
      body: FutureBuilder<void>(
        future: _fetchTeachersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Gagal memuat data: ${snapshot.error}'));
          }

          final teacherProvider = context.watch<TeacherProvider>();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Nama Kelas', style: theme.textTheme.labelLarge),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(hintText: 'Contoh: Kelas 10-A'),
                    validator: (value) => (value == null || value.trim().isEmpty)
                        ? 'Nama kelas tidak boleh kosong'
                        : null,
                  ),
                  const SizedBox(height: 24),
                  Text('Wali Kelas', style: theme.textTheme.labelLarge),
                  const SizedBox(height: 8),
                  if (teacherProvider.isLoading && teacherProvider.teachers.isEmpty)
                    const Center(child: CircularProgressIndicator())
                  else if (teacherProvider.teachers.isEmpty)
                    const Text('Tidak ada data guru. Tambahkan guru terlebih dahulu.')
                  else
                    DropdownButtonFormField<String>(
                      items: teacherProvider.teachers.map((teacher) {
                        return DropdownMenuItem<String>(
                          value: teacher.id,
                          child: Text(teacher.name),
                        );
                      }).toList(),
                      onChanged: (value) => setState(() => _selectedTeacherId = value),
                      validator: (value) => value == null ? 'Pilih seorang wali kelas' : null,
                      hint: const Text('Pilih Wali Kelas'),
                    ),
                  const SizedBox(height: 40),
                  ElevatedButton(
                    onPressed: classProvider.isLoading ? null : _submitForm,
                    child: classProvider.isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Simpan Perubahan'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
