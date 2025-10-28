import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/student.dart';
import '../../domain/entities/class.dart';
import '../providers/student_provider.dart';
import '../providers/class_provider.dart';

class EditStudentPage extends StatefulWidget {
  final Student student;

  const EditStudentPage({super.key, required this.student});

  @override
  State<EditStudentPage> createState() => _EditStudentPageState();
}

class _EditStudentPageState extends State<EditStudentPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _nisController;
  late TextEditingController _emailController;
  String? _selectedClassId;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.student.name);
    _nisController = TextEditingController(text: widget.student.nis);
    _emailController = TextEditingController(text: widget.student.email);
    _selectedClassId = widget.student.classId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nisController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final studentProvider = context.read<StudentProvider>();
      final navigator = Navigator.of(context);

      final success = await studentProvider.updateStudent(
        id: widget.student.id,
        name: _nameController.text,
        nis: _nisController.text,
        email: _emailController.text, 
      );
      
      if(success && navigator.canPop()){
         navigator.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final classProvider = context.watch<ClassProvider>();
    final studentProvider = context.watch<StudentProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Data Siswa'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nama Lengkap', border: OutlineInputBorder()),
                validator: (value) => value!.isEmpty ? 'Nama tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nisController,
                decoration: const InputDecoration(labelText: 'NIS (Nomor Induk Siswa)', border: OutlineInputBorder()),
                validator: (value) => value!.isEmpty ? 'NIS tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder(), filled: true, fillColor: Color.fromARGB(255, 235, 235, 235)),
                keyboardType: TextInputType.emailAddress,
                enabled: false,
              ),
              const SizedBox(height: 16),
              StreamBuilder<List<Class>>(
                stream: classProvider.classesStream,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  var classes = snapshot.data!;
                  
                  if (_selectedClassId != null && !classes.any((c) => c.id == _selectedClassId)) {
                     _selectedClassId = null;
                  }
                  return DropdownButtonFormField<String>(
                    value: _selectedClassId,
                    decoration: const InputDecoration(labelText: 'Kelas Saat Ini', border: OutlineInputBorder(), filled: true, fillColor: Color.fromARGB(255, 235, 235, 235)),
                    items: classes.map((c) {
                      return DropdownMenuItem(value: c.id, child: Text(c.name));
                    }).toList(),
                    onChanged: null, // Don't allow changing class from here, do it from class management
                  );
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: studentProvider.isLoading ? null : _submitForm,
                child: studentProvider.isLoading 
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) 
                  : const Text('Simpan Perubahan'),
              ),
               const SizedBox(height: 12),
              TextButton.icon(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                label: const Text('Hapus Siswa', style: TextStyle(color: Colors.red)),
                onPressed: () => _confirmDelete(context, studentProvider, classProvider),
                style: TextButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  side: BorderSide(color: Colors.red.withAlpha(100)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

    void _confirmDelete(BuildContext context, StudentProvider studentProvider, ClassProvider classProvider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text('Anda yakin ingin menghapus siswa "${widget.student.name}"? Tindakan ini akan menghapus akun login siswa dan tidak dapat dibatalkan.'),
        actions: [
          TextButton(
            child: const Text('Batal'),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
                final navigator = Navigator.of(ctx);
                final mainNavigator = Navigator.of(context);
                await studentProvider.deleteStudent(widget.student.id, classProvider);
                navigator.pop(); // Close dialog
                mainNavigator.pop(); // Go back from edit page
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
