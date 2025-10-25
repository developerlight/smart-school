import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../admin/presentation/providers/student_provider.dart';
import '../../../admin/domain/entities/student.dart';

class StudentHomePage extends StatefulWidget {
  const StudentHomePage({super.key});

  @override
  State<StudentHomePage> createState() => _StudentHomePageState();
}

class _StudentHomePageState extends State<StudentHomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final studentProvider = context.read<StudentProvider>();
      if (studentProvider.students.isEmpty) {
        studentProvider.fetchStudents();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final studentProvider = context.watch<StudentProvider>();
    final theme = Theme.of(context);

    Student? currentStudent;
    if (studentProvider.students.isNotEmpty && authProvider.user?.name != null) {
      try {
        currentStudent = studentProvider.students.firstWhere((s) => s.name == authProvider.user!.name);
      } catch (e) {
        currentStudent = null;
      }
    }

    final List<Map<String, dynamic>> menuItems = [
      {'icon': Icons.calendar_today_outlined, 'label': 'Jadwal Pelajaran', 'route': null},
      {'icon': Icons.grading_outlined, 'label': 'Lihat Nilai', 'route': null},
      {'icon': Icons.check_circle_outline, 'label': 'Absensi', 'route': null},
      {'icon': Icons.payment_outlined, 'label': 'Info Pembayaran', 'route': null},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dasbor Siswa'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            tooltip: 'Logout',
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              color: theme.colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selamat Datang, ${authProvider.user?.name ?? 'Siswa'}',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (studentProvider.isLoading && currentStudent == null)
                      const Center(child: CircularProgressIndicator())
                    else if (currentStudent != null)
                      Row(
                        children: [
                          _InfoChip(label: 'NIS', value: currentStudent.nis),
                          const SizedBox(width: 12),
                          _InfoChip(label: 'Kelas', value: currentStudent.studentClass),
                        ],
                      )
                    else
                      const Text('Informasi detail siswa tidak tersedia.'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            Text('Menu Akademik', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 16),
            GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16.0,
                mainAxisSpacing: 16.0,
                childAspectRatio: 1.2,
              ),
              itemCount: menuItems.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                final item = menuItems[index];
                return _DashboardCard(
                  icon: item['icon'],
                  label: item['label'],
                  // -- PERBAIKAN LINE 117 --
                  onTap: item['route'] != null ? () => context.go(item['route'] as String) : null,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final String value;

  const _InfoChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Chip(
      label: Text('$label: $value'),
      backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
      labelStyle: TextStyle(color: theme.colorScheme.onSurface, fontWeight: FontWeight.w600),
      side: BorderSide(color: theme.colorScheme.primary.withOpacity(0.3)),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _DashboardCard({required this.icon, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isEnabled = onTap != null;

    return Card(
      elevation: isEnabled ? 1 : 0,
      color: isEnabled ? theme.cardColor : theme.disabledColor.withOpacity(0.05),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 40,
              color: isEnabled ? theme.colorScheme.primary : theme.colorScheme.onSurface.withOpacity(0.4),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isEnabled ? theme.colorScheme.onSurface : theme.colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
