import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../../admin/domain/entities/student.dart';
import '../../../admin/presentation/providers/student_provider.dart';
import '../../../../shared/widgets/skeleton_card.dart';

class TeacherStudentListPage extends StatefulWidget {
  const TeacherStudentListPage({super.key});

  @override
  State<TeacherStudentListPage> createState() => _TeacherStudentListPageState();
}

class _TeacherStudentListPageState extends State<TeacherStudentListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.read<StudentProvider>().students.isEmpty) {
        context.read<StudentProvider>().fetchStudents();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudentProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Siswa'),
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.fetchStudents(),
        child: _buildBody(provider, theme),
      ),
    );
  }

  Widget _buildBody(StudentProvider provider, ThemeData theme) {
    if (provider.isLoading && provider.students.isEmpty) {
      return AnimationLimiter(
        child: ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: 8,
          itemBuilder: (context, index) {
            return AnimationConfiguration.staggeredList(
              position: index,
              duration: const Duration(milliseconds: 375),
              child: const SlideAnimation(
                verticalOffset: 50.0,
                child: FadeInAnimation(child: SkeletonCard()),
              ),
            );
          },
        ),
      );
    }

    if (provider.students.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 80, color: theme.colorScheme.secondary.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text('Belum ada data siswa yang terdaftar.', style: theme.textTheme.titleLarge),
          ],
        ),
      );
    }

    return AnimationLimiter(
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: provider.students.length,
        itemBuilder: (context, index) {
          final student = provider.students[index];
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 375),
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: _buildStudentCard(student, theme),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStudentCard(Student student, ThemeData theme) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ListTile(
          leading: CircleAvatar(
            radius: 28,
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Text(
              student.name.isNotEmpty ? student.name[0].toUpperCase() : 'S',
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          title: Text(student.name, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text('NIS: ${student.nis} | Kelas: ${student.studentClass}', maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ),
    );
  }
}
