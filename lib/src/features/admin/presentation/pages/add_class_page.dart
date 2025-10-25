import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../providers/class_provider.dart';
import '../providers/teacher_provider.dart';
import '../../domain/entities/class.dart';
import '../../domain/entities/teacher.dart';

class AddClassPage extends StatefulWidget {
  const AddClassPage({super.key});

  @override
  State<AddClassPage> createState() => _AddClassPageState();
}

class _AddClassPageState extends State<AddClassPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  Teacher? _selectedTeacher;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<ClassProvider>();
    
    final newClass = Class(
      id: 'temp', // ID sementara, Firestore akan generate yang baru
      name: _nameController.text.trim(),
      homeroomTeacherId: _selectedTeacher!.id,
      homeroomTeacherName: _selectedTeacher!.name,
    );

    final success = await provider.addClass(newClass);

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kelas berhasil ditambahkan!'), backgroundColor: Colors.green),
        );
        context.pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.error ?? 'Gagal menambahkan kelas.'), backgroundColor: Theme.of(context).colorScheme.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final classProvider = context.watch<ClassProvider>();
    final teachers = context.watch<TeacherProvider>().teachers;

    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Kelas Baru')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Formulir Kelas Baru',
                        style: theme.textTheme.headlineMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Isi detail di bawah untuk membuat kelas baru.',
                        style: theme.textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      // Input Nama Kelas
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Nama Kelas',
                          hintText: 'Contoh: Kelas 10-A',
                          prefixIcon: Icon(Icons.class_outlined, color: theme.colorScheme.primary),
                        ),
                        validator: (value) => value == null || value.isEmpty ? 'Nama kelas tidak boleh kosong' : null,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                      ),
                      const SizedBox(height: 20),
                      // Dropdown Pilih Wali Kelas
                      DropdownButtonFormField<Teacher>(
                        value: _selectedTeacher,
                        decoration: InputDecoration(
                          labelText: 'Wali Kelas',
                           prefixIcon: Icon(Icons.person_pin_circle_outlined, color: theme.colorScheme.primary),
                        ),
                        hint: const Text('Pilih seorang guru'),
                        items: teachers.map((teacher) {
                          return DropdownMenuItem<Teacher>(
                            value: teacher,
                            child: Text(teacher.name),
                          );
                        }).toList(),
                        onChanged: (teacher) {
                          setState(() {
                            _selectedTeacher = teacher;
                          });
                        },
                        validator: (value) => value == null ? 'Wali kelas harus dipilih' : null,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                      ),
                      const SizedBox(height: 32),
                      // Tombol Simpan
                      ElevatedButton.icon(
                        icon: classProvider.isLoading ? const SizedBox.shrink() : const Icon(Icons.add_circle_outline),
                        label: classProvider.isLoading
                            ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                            : const Text('Buat Kelas'),
                        onPressed: classProvider.isLoading ? null : _submitForm,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

