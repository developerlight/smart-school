import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/student.dart';
import '../providers/student_provider.dart';
import '../providers/class_provider.dart';
import '../../../../shared/widgets/empty_data.dart';
import '../../../../shared/widgets/error_data.dart';

class StudentListPage extends StatelessWidget {
  const StudentListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final studentProvider = context.watch<StudentProvider>();
    final classProvider = context.read<ClassProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Siswa'),
      ),
      body: StreamBuilder<List<Student>>(
        stream: studentProvider.studentsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorData(message: snapshot.error.toString());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const EmptyData(message: 'Belum ada data siswa.');
          }
          final students = snapshot.data!;

          return ListView.builder(
            itemCount: students.length,
            itemBuilder: (context, index) {
              final student = students[index];
              return _buildStudentCard(context, student, classProvider);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/admin/manage-students/add'),
        tooltip: 'Tambah Siswa',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildStudentCard(BuildContext context, Student student, ClassProvider classProvider) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(student.name.substring(0, 1).toUpperCase()),
        ),
        title: Text(student.name),
        subtitle: FutureBuilder<String>(
          future: classProvider.getClassName(student.classId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Text('Memuat kelas...', style: TextStyle(fontStyle: FontStyle.italic));
            }
            return Text(snapshot.data ?? 'Belum ada kelas', 
                style: TextStyle(color: student.classId != null ? Colors.blue : Colors.grey));
          },
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => context.go('/admin/manage-students/edit', extra: student),
        ),
      ),
    );
  }
}
