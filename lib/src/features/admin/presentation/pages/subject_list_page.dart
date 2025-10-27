import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../providers/subject_provider.dart';
import '../../domain/entities/subject.dart';
import '../../../../shared/widgets/empty_data.dart';
import '../../../../shared/widgets/error_data.dart';

class SubjectListPage extends StatelessWidget {
  const SubjectListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Mata Pelajaran'),
      ),
      body: StreamBuilder<List<Subject>>(
        stream: context.watch<SubjectProvider>().subjectsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            // Pastikan tidak ada 'const' di sini juga
            return ErrorData(message: snapshot.error.toString());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            // Menghapus 'const' dari EmptyData
            return const EmptyData(message: 'Belum ada data mata pelajaran. Silakan tambahkan satu.');
          }

          final subjects = snapshot.data!;
          return AnimationLimiter(
            child: ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: subjects.length,
              itemBuilder: (context, index) {
                final subject = subjects[index];
                return AnimationConfiguration.staggeredList(
                  position: index,
                  duration: const Duration(milliseconds: 375),
                  child: SlideAnimation(
                    verticalOffset: 50.0,
                    child: FadeInAnimation(
                      child: _buildSubjectCard(context, subject),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
           _showSubjectFormDialog(context);
        },
        tooltip: 'Tambah Mata Pelajaran',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSubjectCard(BuildContext context, Subject subject) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(subject.name, style: theme.textTheme.titleMedium),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Colors.blue),
              onPressed: () {
                 _showSubjectFormDialog(context, subject: subject);
              },
              tooltip: 'Edit',
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _confirmDelete(context, subject),
              tooltip: 'Hapus',
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Subject subject) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text('Anda yakin ingin menghapus mata pelajaran "${subject.name}"? Tindakan ini tidak bisa dibatalkan.'),
        actions: [
          TextButton(
            child: const Text('Batal'),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          FilledButton(
            child: const Text('Hapus'),
            onPressed: () {
              context.read<SubjectProvider>().deleteSubject(subject.id);
              Navigator.of(ctx).pop();
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
          ),
        ],
      ),
    );
  }

    void _showSubjectFormDialog(BuildContext context, {Subject? subject}) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: subject?.name);
    final provider = context.read<SubjectProvider>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          title: Text(subject == null ? 'Tambah Mata Pelajaran' : 'Edit Mata Pelajaran'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Mata Pelajaran',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama tidak boleh kosong';
                }
                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Batal'),
              onPressed: () => Navigator.of(ctx).pop(),
            ),
            Consumer<SubjectProvider>(
              builder: (context, value, child) {
                return FilledButton(
                  onPressed: value.isLoading
                      ? null
                      : () async {
                          if (formKey.currentState!.validate()) {
                            final navigator = Navigator.of(ctx);
                            bool success;
                            if (subject == null) {
                              success = await provider.addSubject(name: nameController.text);
                            } else {
                              success = await provider.updateSubject(
                                id: subject.id,
                                newName: nameController.text,
                              );
                            }
                            if (success) {
                              navigator.pop();
                            } else {
                              // Error message is shown via provider state
                            }
                          }
                        },
                  child: value.isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Simpan'),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
