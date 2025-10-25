import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/student.dart';
import '../providers/student_provider.dart';

class StudentListPage extends StatelessWidget {
  const StudentListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => StudentProvider(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Manajemen Siswa'),
        ),
        body: Consumer<StudentProvider>(
          builder: (context, provider, child) {
            return StreamBuilder<List<Student>>(
              stream: provider.studentsStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text(
                      'Belum ada data siswa. Tekan tombol + untuk menambahkan.',
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                final students = snapshot.data!;
                return ListView.builder(
                  itemCount: students.length,
                  itemBuilder: (context, index) {
                    final student = students[index];
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(student.name[0]), // Inisial nama
                      ),
                      title: Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('NIS: ${student.nis}'),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () {
                        // TODO: Navigasi ke halaman detail siswa
                      },
                    );
                  },
                );
              },
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => context.go('/admin/students/add'),
          tooltip: 'Tambah Siswa',
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
