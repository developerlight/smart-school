import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/teacher.dart';
import '../providers/teacher_provider.dart';

class EditTeacherPage extends StatefulWidget {
  final Teacher teacher;
  const EditTeacherPage({super.key, required this.teacher});

  @override
  State<EditTeacherPage> createState() => _EditTeacherPageState();
}

class _EditTeacherPageState extends State<EditTeacherPage> {
  late final GlobalKey<FormState> _formKey;
  late final TextEditingController _nameController;
  late final TextEditingController _nikController;

  @override
  void initState() {
    super.initState();
    _formKey = GlobalKey<FormState>();
    _nameController = TextEditingController(text: widget.teacher.name);
    _nikController = TextEditingController(text: widget.teacher.nik);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nikController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<TeacherProvider>();
    final updatedTeacher = widget.teacher.copyWith(
      name: _nameController.text.trim(),
      nik: _nikController.text.trim(),
    );

    final success = await provider.updateTeacher(updatedTeacher);

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data guru berhasil diperbarui!'), backgroundColor: Colors.green),
        );
        context.pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.error ?? 'Gagal memperbarui data.'), backgroundColor: Theme.of(context).colorScheme.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLoading = context.watch<TeacherProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Guru')),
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
                        'Edit Informasi Guru',
                        style: theme.textTheme.headlineMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Perbarui detail guru di bawah ini.',
                        style: theme.textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      _buildTextFormField(
                        controller: _nameController,
                        labelText: 'Nama Lengkap',
                        prefixIcon: Icons.person_outline,
                        validator: (value) => value == null || value.isEmpty ? 'Nama tidak boleh kosong' : null,
                      ),
                      const SizedBox(height: 20),
                      _buildTextFormField(
                        controller: _nikController,
                        labelText: 'Nomor Induk Kependudukan (NIK)',
                        prefixIcon: Icons.badge_outlined,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'NIK tidak boleh kosong';
                          if (value.length != 16) return 'NIK harus terdiri dari 16 digit';
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      // Email Field (Read-only)
                      TextFormField(
                        initialValue: widget.teacher.email,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: 'Alamat Email (Tidak dapat diubah)',
                          prefixIcon: Icon(Icons.email_outlined, color: theme.colorScheme.onSurface.withAlpha(102)), // PERBAIKAN
                          filled: true,
                          fillColor: theme.colorScheme.onSurface.withAlpha(13), // PERBAIKAN
                          border: theme.inputDecorationTheme.border,
                          enabledBorder: theme.inputDecorationTheme.border,
                          focusedBorder: theme.inputDecorationTheme.border,
                        ),
                      ),
                      const SizedBox(height: 32),
                      ElevatedButton.icon(
                        icon: isLoading ? const SizedBox.shrink() : const Icon(Icons.save_as_outlined),
                        label: isLoading
                            ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                            : const Text('Simpan Perubahan'),
                        onPressed: isLoading ? null : _submitForm,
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

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String labelText,
    required IconData prefixIcon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: labelText,
        prefixIcon: Icon(prefixIcon, color: Theme.of(context).colorScheme.primary),
      ),
      keyboardType: keyboardType,
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
    );
  }
}
