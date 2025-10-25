import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/student_provider.dart';
import '../providers/teacher_provider.dart';
import '../providers/class_provider.dart'; // Impor ClassProvider

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Panggil semua data yang diperlukan untuk dasbor
      context.read<StudentProvider>().fetchStudents();
      context.read<TeacherProvider>().fetchTeachers();
      context.read<ClassProvider>().fetchClasses(); // Ambil data kelas
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final studentCount = context.watch<StudentProvider>().students.length;
    final teacherCount = context.watch<TeacherProvider>().teachers.length;
    final classCount = context.watch<ClassProvider>().classes.length; // Dapatkan jumlah kelas

    final List<Map<String, dynamic>> menuItems = [
      {'icon': Icons.people_alt_outlined, 'label': 'Manajemen Siswa', 'route': '/admin/manage-students'},
      {'icon': Icons.school_outlined, 'label': 'Manajemen Guru', 'route': '/admin/manage-teachers'},
      {'icon': Icons.class_outlined, 'label': 'Manajemen Kelas', 'route': '/admin/manage-classes'}, // Aktifkan rute
      {'icon': Icons.assessment_outlined, 'label': 'Laporan', 'route': null},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dasbor Admin'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            tooltip: 'Logout',
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Refresh semua data saat pull-to-refresh
          await context.read<StudentProvider>().fetchStudents();
          await context.read<TeacherProvider>().fetchTeachers();
          await context.read<ClassProvider>().fetchClasses();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ringkasan', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 16),
              // Kartu Statistik
              GridView.count(
                crossAxisCount: 2, // Default 2 kolom
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16.0,
                crossAxisSpacing: 16.0,
                childAspectRatio: 2.5,
                children: [
                  _StatCard(title: 'Total Siswa', count: studentCount.toString(), icon: Icons.people, color: Colors.blue),
                  _StatCard(title: 'Total Guru', count: teacherCount.toString(), icon: Icons.school, color: Colors.orange),
                  _StatCard(title: 'Total Kelas', count: classCount.toString(), icon: Icons.class_, color: Colors.green), // Tambahkan kartu kelas
                ],
              ),
              const SizedBox(height: 24),
              Text('Menu Manajemen', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 16),
              // Menu Navigasi
              AnimationLimiter(
                child: GridView.builder(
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
                    return AnimationConfiguration.staggeredGrid(
                      position: index,
                      columnCount: 2,
                      duration: const Duration(milliseconds: 375),
                      child: ScaleAnimation(
                        child: FadeInAnimation(
                          child: _DashboardCard(
                            icon: item['icon'],
                            label: item['label'],
                            onTap: item['route'] != null ? () => context.go(item['route']) : null,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Kartu untuk statistik ringkasan
class _StatCard extends StatelessWidget {
  final String title;
  final String count;
  final IconData icon;
  final Color color;

  const _StatCard({required this.title, required this.count, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    count,
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(title, style: theme.textTheme.bodyMedium, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Kartu untuk menu navigasi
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
      color: isEnabled ? theme.cardColor : theme.disabledColor.withOpacity(0.1),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 40,
              color: isEnabled
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withOpacity(0.4),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isEnabled
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
